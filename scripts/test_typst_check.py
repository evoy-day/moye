"""Stdlib-only unit tests for scripts/typst-check.

Run with:
    python3 -m unittest discover -s scripts -p 'test_*.py' -v
"""
import importlib.machinery
import importlib.util
import io
import json
import os
import subprocess
import tempfile
import unittest
from contextlib import ExitStack, redirect_stderr, redirect_stdout
from unittest import mock

SCRIPT_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "typst-check")
_UNSET = object()


def _load_typst_check():
    loader = importlib.machinery.SourceFileLoader("typst_check_under_test", SCRIPT_PATH)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


tc = _load_typst_check()

try:
    from PIL import Image as PILImage
except ImportError:
    PILImage = None


def _run_main(
    argv,
    *,
    which_return=_UNSET,
    run_side_effect=_UNSET,
    inspect_return=_UNSET,
):
    """Invoke tc.main() with patched argv/which/subprocess/inspect_pdf."""
    stdout_buf = io.StringIO()
    stderr_buf = io.StringIO()
    exit_code = None
    run_mock = None
    inspect_mock = None

    with ExitStack() as stack:
        stack.enter_context(mock.patch.object(tc.sys, "argv", ["typst-check", *argv]))
        if which_return is not _UNSET:
            stack.enter_context(mock.patch.object(tc.shutil, "which", return_value=which_return))
        if run_side_effect is not _UNSET:
            run_mock = mock.Mock(side_effect=run_side_effect)
            stack.enter_context(mock.patch.object(tc.subprocess, "run", run_mock))
        if inspect_return is not _UNSET:
            inspect_mock = mock.Mock(return_value=inspect_return)
            stack.enter_context(mock.patch.object(tc, "inspect_pdf", inspect_mock))

        with redirect_stdout(stdout_buf), redirect_stderr(stderr_buf):
            try:
                tc.main()
            except SystemExit as exc:
                exit_code = exc.code

    return exit_code, stdout_buf.getvalue(), stderr_buf.getvalue(), run_mock, inspect_mock


class _FakeImage:
    """Minimal image stub matching the PIL subset used by compute_fill_pct."""

    def __init__(self, width, height, dark_rows=()):
        self.width = width
        self.height = height
        self.dark_rows = set(dark_rows)
        self.size = (width, height)
        self._y_offset = 0
        self.convert_mode = None

    def convert(self, mode):
        self.convert_mode = mode
        return self

    def crop(self, box):
        _, top, _, bottom = box
        child = _FakeImage(
            self.width,
            self.height,
            [y for y in self.dark_rows if top <= y < bottom],
        )
        child._y_offset = top
        return child

    def point(self, fn):
        # Mimic PIL point() thresholding: keep dark pixels that map non-zero.
        keep = [y for y in self.dark_rows if fn(0) and not fn(255)]
        out = _FakeImage(self.width, self.height, keep)
        out._y_offset = self._y_offset
        return out

    def getbbox(self):
        if not self.dark_rows:
            return None
        rel = [y - self._y_offset for y in self.dark_rows]
        return (0, min(rel), self.width, max(rel) + 1)


class ParseArgsTests(unittest.TestCase):
    def test_basic_typ_and_default_output(self):
        self.assertEqual(tc.parse_args(["doc.typ"]), ("doc.typ", None, False, []))

    def test_explicit_output_pdf(self):
        self.assertEqual(
            tc.parse_args(["doc.typ", "out.pdf"]), ("doc.typ", "out.pdf", False, [])
        )

    def test_pdf_input(self):
        self.assertEqual(tc.parse_args(["doc.pdf"]), ("doc.pdf", None, False, []))

    def test_json_flag_in_multiple_positions(self):
        cases = [
            (["--json", "doc.typ"], ("doc.typ", None, True, [])),
            (["doc.typ", "--json"], ("doc.typ", None, True, [])),
            (["doc.typ", "out.pdf", "--json"], ("doc.typ", "out.pdf", True, [])),
            (["doc.typ", "--json", "out.pdf"], ("doc.typ", "out.pdf", True, [])),
            (["--json", "doc.pdf"], ("doc.pdf", None, True, [])),
        ]
        for argv, expected in cases:
            with self.subTest(argv=argv):
                self.assertEqual(tc.parse_args(argv), expected)

    def test_double_dash_forwards_extra_typst_args(self):
        extra = [
            "--font-path",
            "/fonts",
            "--package-path",
            "/pkg",
            "--root",
            "/root",
        ]
        self.assertEqual(
            tc.parse_args(["doc.typ", "--", *extra]),
            ("doc.typ", None, False, extra),
        )
        self.assertEqual(
            tc.parse_args(["doc.typ", "out.pdf", "--json", "--", *extra]),
            ("doc.typ", "out.pdf", True, extra),
        )

    def test_double_dash_forwards_flag_like_tokens_verbatim(self):
        self.assertEqual(
            tc.parse_args(["doc.typ", "--", "--json", "--help", "--", "-x"]),
            ("doc.typ", None, False, ["--json", "--help", "--", "-x"]),
        )
        self.assertEqual(tc.parse_args(["doc.typ", "--"]), ("doc.typ", None, False, []))
        self.assertEqual(tc.parse_args(["doc.pdf", "--"]), ("doc.pdf", None, False, []))

    def test_unknown_flag_before_double_dash_rejected(self):
        cases = [
            (["--bogus", "doc.typ"], "--bogus"),
            (["doc.typ", "--font-path", "/fonts"], "--font-path"),
        ]
        for argv, bad in cases:
            with self.subTest(argv=argv):
                stdout_buf = io.StringIO()
                stderr_buf = io.StringIO()
                with redirect_stdout(stdout_buf), redirect_stderr(stderr_buf):
                    with self.assertRaises(SystemExit) as ctx:
                        tc.parse_args(argv)
                self.assertEqual(ctx.exception.code, 1)
                self.assertIn(f"Unknown option: {bad}", stderr_buf.getvalue())
                self.assertIn("Usage: typst-check", stderr_buf.getvalue())

    def test_help_flag(self):
        for flag in ("--help", "-h"):
            with self.subTest(flag=flag):
                stdout_buf = io.StringIO()
                stderr_buf = io.StringIO()
                with redirect_stdout(stdout_buf), redirect_stderr(stderr_buf):
                    with self.assertRaises(SystemExit) as ctx:
                        tc.parse_args([flag])
                self.assertEqual(ctx.exception.code, 0)
                help_text = stdout_buf.getvalue()
                self.assertIn("Usage: typst-check", help_text)
                self.assertIn("[-- <typst-compile-args>...]", help_text)
                self.assertIn("-- <args...>", help_text)
                self.assertIn("pypdfium2", help_text)
                self.assertIn("pillow", help_text)
                self.assertIn("pypdf", help_text)

    def test_missing_positionals_errors(self):
        for argv in ([], ["--json"], ["--", "--root", "."]):
            with self.subTest(argv=argv):
                stdout_buf = io.StringIO()
                stderr_buf = io.StringIO()
                with redirect_stdout(stdout_buf), redirect_stderr(stderr_buf):
                    with self.assertRaises(SystemExit) as ctx:
                        tc.parse_args(argv)
                self.assertEqual(ctx.exception.code, 1)
                self.assertIn("Usage: typst-check", stderr_buf.getvalue())

    def test_too_many_positionals_errors(self):
        stdout_buf = io.StringIO()
        stderr_buf = io.StringIO()
        with redirect_stdout(stdout_buf), redirect_stderr(stderr_buf):
            with self.assertRaises(SystemExit) as ctx:
                tc.parse_args(["a.typ", "b.pdf", "c.pdf"])
        self.assertEqual(ctx.exception.code, 1)
        self.assertIn("Usage: typst-check", stderr_buf.getvalue())


class HelperFunctionTests(unittest.TestCase):
    def test_strip_ansi(self):
        self.assertEqual(tc.strip_ansi("\x1b[31merror\x1b[0m: bad"), "error: bad")
        self.assertEqual(
            tc.strip_ansi("\x1b[1;33mwarning:\x1b[0m \x1b[38;5;208mfoo\x1b[m"),
            "warning: foo",
        )
        self.assertEqual(tc.strip_ansi("warning: plain"), "warning: plain")
        self.assertEqual(tc.strip_ansi(""), "")

    def test_is_sparse_last_page_boundaries(self):
        self.assertEqual(tc.SPARSE_FILL_PCT, 20)
        self.assertEqual(tc.SPARSE_LOW_FILL_CHARS, 45)
        self.assertEqual(tc.SPARSE_CHARS, 120)

        cases = [
            (None, 5, 0, False),
            (0, 5, 0, False),
            (1, 5, 0, False),
            (1, None, 0, False),
            (2, 19, 500, True),
            (2, 20, 500, False),
            (2, 20, 119, True),
            (2, 20, 120, False),
            (2, 44, 119, True),
            (2, 44, 120, False),
            (2, 45, 0, False),
            (2, 45, 119, False),
            (2, 100, 0, False),
            (2, None, 119, True),
            (2, None, 120, False),
            (3, 0, 0, True),
            (3, 44, 119, True),
            (3, 45, 0, False),
        ]
        for pages, fill_pct, chars, expected in cases:
            with self.subTest(pages=pages, fill_pct=fill_pct, chars=chars):
                self.assertEqual(tc.is_sparse_last_page(pages, fill_pct, chars), expected)

    def test_compute_fill_pct_with_fake_image_stub(self):
        # 100px tall -> 6px header/footer bands -> 88px content area.
        img = _FakeImage(100, 100, range(20, 80))
        self.assertEqual(tc.compute_fill_pct(img), 68)
        self.assertEqual(img.convert_mode, "L")

        # Full body span (6..93) fills 100% of content area.
        self.assertEqual(tc.compute_fill_pct(_FakeImage(100, 100, range(6, 94))), 100)

        # Header/footer-only marks are excluded by the 6% bands.
        self.assertEqual(tc.compute_fill_pct(_FakeImage(100, 100, range(0, 6))), 0)
        self.assertEqual(tc.compute_fill_pct(_FakeImage(100, 100, range(94, 100))), 0)

        # Blank page, zero-width page, and tiny page.
        self.assertEqual(tc.compute_fill_pct(_FakeImage(100, 100, [])), 0)
        self.assertEqual(tc.compute_fill_pct(_FakeImage(0, 100, [0])), 0)
        self.assertEqual(tc.compute_fill_pct(_FakeImage(10, 2, [0, 1])), 0)

    @unittest.skipUnless(PILImage is not None, "Pillow not installed")
    def test_compute_fill_pct_with_pillow(self):
        img = PILImage.new("L", (100, 100), 255)
        pixels = img.load()
        for y in range(20, 80):
            for x in range(100):
                pixels[x, y] = 0
        self.assertEqual(tc.compute_fill_pct(img), 68)


class MainEndToEndTests(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.tmpdir = self._tmp.name

    def _write(self, name, data=b"x"):
        path = os.path.join(self.tmpdir, name)
        parent = os.path.dirname(path)
        if parent:
            os.makedirs(parent, exist_ok=True)
        with open(path, "wb") as f:
            f.write(data)
        return path

    def _compile_runner(self, out_pdf, pdf_bytes=b"%PDF-1.4\n", stderr="", returncode=0):
        def fake_run(cmd, **kwargs):
            if returncode == 0:
                parent = os.path.dirname(out_pdf)
                if parent:
                    os.makedirs(parent, exist_ok=True)
                with open(out_pdf, "wb") as f:
                    f.write(pdf_bytes)
            return subprocess.CompletedProcess(cmd, returncode, stdout="", stderr=stderr)

        return fake_run

    def _fail_if_called(self, cmd, **kwargs):
        self.fail(f"subprocess.run should not have been called: {cmd}")

    def test_compile_success_forwards_double_dash_args_in_order(self):
        src = self._write("doc.typ", b"= Hello\n")
        out_pdf = os.path.join(self.tmpdir, "out", "result.pdf")
        pdf_bytes = b"%PDF-1.4\nfake pdf payload"
        captured = {}

        def fake_run(cmd, **kwargs):
            captured["cmd"] = cmd
            captured["kwargs"] = kwargs
            parent = os.path.dirname(cmd[-1])
            if parent:
                os.makedirs(parent, exist_ok=True)
            with open(cmd[-1], "wb") as f:
                f.write(pdf_bytes)
            return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")

        exit_code, stdout, stderr, run_mock, inspect_mock = _run_main(
            [
                src,
                out_pdf,
                "--json",
                "--",
                "--package-path",
                "/pkg",
                "--font-path",
                "/fonts",
                "--root",
                "/root",
            ],
            which_return="/opt/bin/typst",
            run_side_effect=fake_run,
            inspect_return={
                "pages": 3,
                "last_page_fill_pct": 72,
                "last_page_chars": 320,
            },
        )

        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        self.assertEqual(
            captured["cmd"],
            [
                "/opt/bin/typst",
                "compile",
                "--package-path",
                "/pkg",
                "--font-path",
                "/fonts",
                "--root",
                "/root",
                src,
                out_pdf,
            ],
        )
        self.assertEqual(
            captured["kwargs"],
            {
                "capture_output": True,
                "text": True,
                "timeout": tc.COMPILE_TIMEOUT_SEC,
                "check": False,
            },
        )
        run_mock.assert_called_once()
        inspect_mock.assert_called_once_with(os.path.abspath(out_pdf))

        payload = json.loads(stdout)
        self.assertEqual(
            set(payload.keys()),
            {
                "ok",
                "pdf",
                "pages",
                "size_bytes",
                "last_page_fill_pct",
                "last_page_chars",
                "sparse_last_page",
                "warnings",
                "elapsed_ms",
            },
        )
        self.assertTrue(payload["ok"])
        self.assertEqual(payload["pdf"], os.path.abspath(out_pdf))
        self.assertEqual(payload["pages"], 3)
        self.assertEqual(payload["size_bytes"], len(pdf_bytes))
        self.assertEqual(payload["last_page_fill_pct"], 72)
        self.assertEqual(payload["last_page_chars"], 320)
        self.assertFalse(payload["sparse_last_page"])
        self.assertEqual(payload["warnings"], 0)
        self.assertIsInstance(payload["elapsed_ms"], int)
        self.assertGreaterEqual(payload["elapsed_ms"], 0)
        self.assertEqual(
            stdout.strip(),
            json.dumps(payload, separators=(",", ":"), ensure_ascii=False),
        )

    def test_compile_success_default_output_and_which_fallback(self):
        src = self._write("doc.typ", b"= Default output\n")
        expected_out = os.path.join(self.tmpdir, "doc.pdf")
        pdf_bytes = b"%PDF-1.4 default output"
        captured = {}

        def fake_run(cmd, **kwargs):
            captured["cmd"] = cmd
            with open(expected_out, "wb") as f:
                f.write(pdf_bytes)
            return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")

        exit_code, stdout, stderr, _, _ = _run_main(
            [src],
            which_return=None,
            run_side_effect=fake_run,
            inspect_return={
                "pages": 2,
                "last_page_fill_pct": 80,
                "last_page_chars": 200,
            },
        )

        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        self.assertEqual(captured["cmd"], ["typst", "compile", src, expected_out])
        lines = stdout.splitlines()
        self.assertEqual(len(lines), 1)
        self.assertTrue(lines[0].startswith("OK: doc.pdf | pages=2 |"))
        self.assertIn("last_page_fill=80% (200 chars)", lines[0])
        self.assertIn("warnings=0", lines[0])

    def test_compile_nonzero_exit_emits_json_error_payload(self):
        src = self._write("bad.typ", b"#let x = ")
        out_pdf = os.path.join(self.tmpdir, "bad.pdf")
        error_text = "error: unknown variable: foo"

        def fake_run(cmd, **kwargs):
            return subprocess.CompletedProcess(
                cmd, 2, stdout="", stderr=f"\x1b[31m{error_text}\x1b[0m\n"
            )

        exit_code, stdout, stderr, _, inspect_mock = _run_main(
            [src, out_pdf, "--json"],
            which_return="/usr/bin/typst",
            run_side_effect=fake_run,
            inspect_return={
                "pages": 1,
                "last_page_fill_pct": 50,
                "last_page_chars": 10,
            },
        )

        self.assertEqual(exit_code, 2)
        inspect_mock.assert_not_called()
        self.assertEqual(stderr.strip(), error_text)
        payload = json.loads(stdout)
        self.assertEqual(
            set(payload.keys()),
            {
                "ok",
                "pdf",
                "pages",
                "size_bytes",
                "last_page_fill_pct",
                "last_page_chars",
                "sparse_last_page",
                "warnings",
                "elapsed_ms",
                "error",
            },
        )
        self.assertFalse(payload["ok"])
        self.assertEqual(payload["pdf"], os.path.abspath(out_pdf))
        self.assertIsNone(payload["pages"])
        self.assertEqual(payload["size_bytes"], 0)
        self.assertIsNone(payload["last_page_fill_pct"])
        self.assertEqual(payload["last_page_chars"], 0)
        self.assertFalse(payload["sparse_last_page"])
        self.assertEqual(payload["warnings"], 0)
        self.assertEqual(payload["error"], error_text)
        self.assertIsInstance(payload["elapsed_ms"], int)

    def test_warnings_truncated_after_five(self):
        src = self._write("warn.typ", b"= Warnings\n")
        out_pdf = os.path.join(self.tmpdir, "warn.pdf")
        warning_lines = [
            f"warning: unknown font family: Font{i}" for i in range(1, 8)
        ]
        stderr_text = (
            "\n".join(
                [f"\x1b[33m{warning_lines[0]}\x1b[0m"]
                + [f"  {line}" for line in warning_lines[1:]]
            )
            + "\n"
        )

        exit_code, stdout, stderr, _, _ = _run_main(
            [src, out_pdf],
            which_return="/usr/bin/typst",
            run_side_effect=self._compile_runner(
                out_pdf, pdf_bytes=b"%PDF-1.4 warnings", stderr=stderr_text
            ),
            inspect_return={
                "pages": 2,
                "last_page_fill_pct": 80,
                "last_page_chars": 200,
            },
        )

        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        lines = stdout.splitlines()
        self.assertEqual(len(lines), 7)
        self.assertTrue(lines[0].startswith("OK: warn.pdf | pages=2 |"))
        self.assertIn("warnings=7", lines[0])
        self.assertEqual(lines[1:6], warning_lines[:5])
        self.assertEqual(lines[6], "warning: ... (+2 more)")
        self.assertFalse(any("HINT:" in line for line in lines))

    def test_sparse_last_page_hint(self):
        src = self._write("sparse.typ", b"= Sparse\n")
        out_pdf = os.path.join(self.tmpdir, "sparse.pdf")

        cases = [
            (
                {"pages": 3, "last_page_fill_pct": 15, "last_page_chars": 30},
                "HINT: last page is sparse (~15% filled, 30 chars); "
                "tighten spacing or trim content to avoid trailing overflow",
            ),
            (
                {"pages": 2, "last_page_fill_pct": None, "last_page_chars": 10},
                "HINT: last page is sparse (10 chars); "
                "tighten spacing or trim content to avoid trailing overflow",
            ),
        ]
        for info, expected_hint in cases:
            with self.subTest(info=info):
                exit_code, stdout, stderr, _, _ = _run_main(
                    [src, out_pdf],
                    which_return="/usr/bin/typst",
                    run_side_effect=self._compile_runner(out_pdf),
                    inspect_return=info,
                )
                self.assertIsNone(exit_code)
                self.assertEqual(stderr, "")
                lines = stdout.splitlines()
                self.assertEqual(lines[-1], expected_hint)

        # Non-sparse multi-page document should not emit a HINT line.
        exit_code, stdout, stderr, _, _ = _run_main(
            [src, out_pdf],
            which_return="/usr/bin/typst",
            run_side_effect=self._compile_runner(out_pdf),
            inspect_return={
                "pages": 2,
                "last_page_fill_pct": 80,
                "last_page_chars": 300,
            },
        )
        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        self.assertNotIn("HINT:", stdout)

    def test_pdf_direct_inspection_skips_compile(self):
        pdf_bytes = b"%PDF-1.4 existing"
        pdf_path = self._write("existing.pdf", pdf_bytes)
        info = {"pages": 4, "last_page_fill_pct": 88, "last_page_chars": 410}

        exit_code, stdout, stderr, run_mock, inspect_mock = _run_main(
            [pdf_path, "--json"],
            run_side_effect=self._fail_if_called,
            inspect_return=info,
        )

        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        run_mock.assert_not_called()
        inspect_mock.assert_called_once_with(os.path.abspath(pdf_path))
        payload = json.loads(stdout)
        self.assertTrue(payload["ok"])
        self.assertEqual(payload["pdf"], os.path.abspath(pdf_path))
        self.assertEqual(payload["pages"], 4)
        self.assertEqual(payload["size_bytes"], len(pdf_bytes))
        self.assertEqual(payload["last_page_fill_pct"], 88)
        self.assertEqual(payload["last_page_chars"], 410)
        self.assertFalse(payload["sparse_last_page"])
        self.assertEqual(payload["warnings"], 0)

        # Human-readable mode for direct PDF inspection.
        exit_code, stdout, stderr, run_mock, _ = _run_main(
            [pdf_path],
            run_side_effect=self._fail_if_called,
            inspect_return=info,
        )
        self.assertIsNone(exit_code)
        self.assertEqual(stderr, "")
        run_mock.assert_not_called()
        self.assertTrue(stdout.startswith("OK: existing.pdf | pages=4 |"))
        self.assertIn("last_page_fill=88% (410 chars)", stdout)

    def test_pdf_with_extra_typst_args_fails_clearly(self):
        pdf_path = self._write("existing.pdf", b"%PDF-1.4 existing")
        expected_msg = (
            "Extra typst compile arguments after '--' cannot be used with a .pdf input"
        )

        # JSON mode.
        exit_code, stdout, stderr, run_mock, inspect_mock = _run_main(
            [pdf_path, "--json", "--", "--root", "."],
            run_side_effect=self._fail_if_called,
            inspect_return={
                "pages": 1,
                "last_page_fill_pct": 100,
                "last_page_chars": 50,
            },
        )
        self.assertEqual(exit_code, 1)
        run_mock.assert_not_called()
        inspect_mock.assert_not_called()
        self.assertEqual(stderr.strip(), expected_msg)
        payload = json.loads(stdout)
        self.assertFalse(payload["ok"])
        self.assertEqual(payload["pdf"], os.path.abspath(pdf_path))
        self.assertIsNone(payload["pages"])
        self.assertEqual(payload["size_bytes"], 0)
        self.assertIsNone(payload["last_page_fill_pct"])
        self.assertEqual(payload["last_page_chars"], 0)
        self.assertFalse(payload["sparse_last_page"])
        self.assertEqual(payload["warnings"], 0)
        self.assertEqual(payload["error"], expected_msg)
        self.assertIsInstance(payload["elapsed_ms"], int)

        # Human-readable mode.
        exit_code, stdout, stderr, _, _ = _run_main(
            [pdf_path, "--", "--root", "."],
            run_side_effect=self._fail_if_called,
            inspect_return={
                "pages": 1,
                "last_page_fill_pct": 100,
                "last_page_chars": 50,
            },
        )
        self.assertEqual(exit_code, 1)
        self.assertEqual(stdout, "")
        self.assertEqual(stderr.strip(), expected_msg)

    def test_missing_input_file_json_error(self):
        missing = os.path.join(self.tmpdir, "missing.typ")
        expected_msg = f"Input file not found: {missing}"

        exit_code, stdout, stderr, _, _ = _run_main(
            [missing, "--json"],
            run_side_effect=self._fail_if_called,
        )
        self.assertEqual(exit_code, 1)
        self.assertEqual(stderr.strip(), expected_msg)
        payload = json.loads(stdout)
        self.assertFalse(payload["ok"])
        self.assertEqual(payload["pdf"], os.path.abspath(missing))
        self.assertEqual(payload["error"], expected_msg)

    def test_typst_executable_not_found_exit_127(self):
        src = self._write("doc.typ")

        def raise_not_found(cmd, **kwargs):
            raise FileNotFoundError(cmd[0])

        exit_code, stdout, stderr, _, _ = _run_main(
            [src, "--json"],
            which_return="/no/such/typst",
            run_side_effect=raise_not_found,
        )
        self.assertEqual(exit_code, 127)
        self.assertEqual(stderr.strip(), "typst executable not found in PATH")
        payload = json.loads(stdout)
        self.assertFalse(payload["ok"])
        self.assertEqual(payload["error"], "typst executable not found in PATH")

    def test_compile_timeout_exit_124(self):
        src = self._write("doc.typ")

        def raise_timeout(cmd, **kwargs):
            raise subprocess.TimeoutExpired(cmd, tc.COMPILE_TIMEOUT_SEC)

        exit_code, stdout, stderr, _, _ = _run_main(
            [src],
            which_return="/usr/bin/typst",
            run_side_effect=raise_timeout,
        )
        self.assertEqual(exit_code, 124)
        self.assertEqual(stdout, "")
        self.assertIn("timed out", stderr)

    def test_compile_success_but_output_pdf_missing(self):
        src = self._write("doc.typ")

        def no_output_run(cmd, **kwargs):
            return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")

        exit_code, stdout, stderr, _, _ = _run_main(
            [src, "--json"],
            which_return="/usr/bin/typst",
            run_side_effect=no_output_run,
        )
        self.assertEqual(exit_code, 1)
        payload = json.loads(stdout)
        self.assertFalse(payload["ok"])
        self.assertIn("output PDF not found", payload["error"])


if __name__ == "__main__":
    unittest.main()
