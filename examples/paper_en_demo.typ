#import "@local/moye:0.1.0": *

#show: paper-en.with(
  title: "Checkpoint-Aware Context Compaction for Stateful Multi-Turn Tool-Using Agents",
  authors: (
    (name: "Alex Chen", affiliation: "Dept. of Computer Science, Mingde University", email: "alex.chen@example.edu"),
    (name: "Lin Wang", affiliation: "Systems & AI Engineering Lab", email: "lin.wang@example.edu"),
  ),
  abstract: [Stateful agentic bridges frequently invoke high-fidelity context compaction before exceeding upstream payload limits. However, when a turn is cancelled or disconnected after compaction succeeds but before turn completion, deferred cache persistence leaves stale byte counters that trigger redundant compaction loops on subsequent retries. We introduce immediate post-compaction state commitment paired with database checkpoint monotonicity verification, eliminating duplicate compactions across disconnects and hard crashes with zero runtime overhead.],
  keywords: ("Agentic Systems", "Context Compaction", "Fault Tolerance", "Stateful Tool Loops"),
  venue: "IEEE Transactions on Cloud & Agentic Systems (Preprint)",
  style: "ieee", // Switch to "preprint" for single-column arXiv/NeurIPS layout
)

= Introduction

Long-horizon reasoning agents routinely accumulate tens of megabytes of multimodal observations across tool-calling subrounds. To stay beneath strict upstream payload ceilings ($B_max = 20" MB"$), proxy bridges perform proactive context compaction once the estimated active wire payload exceeds a safety watermark $B_"th" = 11" MB"$.

A subtle consistency hazard arises under partial failure: if compaction writes a durable `CHECKPOINT` record to the underlying conversation database at step $k^*$, yet the main generation turn is subsequently interrupted before finalizing its response, deferred end-of-turn persistence leaves the bridge's local counter stuck at its pre-compaction watermark. On the next user retry, the stale counter overrides the ground-truth post-checkpoint byte count and forces an expensive duplicate compaction cycle.

= Checkpoint-Monotonic State Tracking

Let $M_"cache"$ denote the bridge's cached post-compaction media byte estimate, $c_"cache" in ZZ union {-1}$ denote the highest database checkpoint index observed when $M_"cache"$ was persisted, and $c_"db"$ denote the current maximum index of `step_type = 23` in the session SQLite log.

#definition(title: "Stale Media Counter")[
  A cached session record $(M_"cache", c_"cache")$ is *checkpoint-stale* whenever $c_"cache" != bot$ and $c_"db" > c_"cache"$.
]

#theorem(title: "Duplicate Compaction Freedom")[
  Suppose the bridge commits $(M_"cache" <- 0, c_"cache" <- c_"db")$ immediately upon successful compaction and resets stale records whenever $c_"db" > c_"cache"$. Then any retry following an interrupted post-compaction turn with post-checkpoint payload $B_"post" < B_"th"$ executes zero redundant compactions.
]

#proof[
  Case 1 (clean disconnect): immediate persistence guarantees $M_"cache" = 0$ and $c_"cache" = c_"db"$ prior to interruption, so the effective prior payload is $max(B_"post", 0) = B_"post" < B_"th"$. Case 2 (hard crash before flush): on recovery, $c_"db" > c_"cache"$ triggers the monotonicity guard, resetting $M_"cache" <- 0$ before evaluating the compaction threshold.
]

#algorithm(
  title: "Checkpoint-Guarded Compaction Decision",
  inputs: [Session state $(M_"cache", c_"cache")$, DB wire bytes $B_"db"$, DB checkpoint $c_"db"$],
  outputs: [Boolean trigger `should_compact`],
  [*if* $c_"cache" != bot$ *and* $c_"db" > c_"cache"$ *then*],
  [#h(1.2em) $M_"cache" <- 0$; $c_"cache" <- c_"db"$; persist immediately],
  [$B_"eff" <- max(B_"db", M_"cache") + B_"turn"$],
  [*if* $B_"eff" > B_"th"$ *then return* `true` *else return* `false`],
)

= Experimental Evaluation

We evaluate four failure-injection scenarios in unit and integration harnesses covering post-compaction client disconnects, process crashes, mid-turn native compaction, and legacy cache compatibility (@tab-results).

#figure(
  booktabs-table(
    columns: (1.9fr, 0.8fr, 0.8fr),
    align: (left + horizon, center + horizon, right + horizon),
    headers: ("Failure Scenario", "Legacy", "Ours"),
    [Disconnect after `/compact`], [2× compact], [1× (0 dup)],
    [Crash after native 256K compact], [2× compact], [1× (0 dup)],
    [Abort with 12 MB new tool images], [Misses 12 MB], [Accurately tracks],
    [Legacy cache without `cp_idx`], [Preserved], [Preserved],
  ),
  caption: [Comparison of compaction behavior under mid-turn failure injection.],
) <tab-results>

Across all 61 regression tests, the proposed two-layer safeguard adds less than $0.3" ms"$ per turn while completely eliminating redundant 80–110 s compaction stalls.

#references(
  [A. Vaswani et al., "Attention Is All You Need," in *Proc. NeurIPS*, 2017, pp. 5998–6008.],
  [L. Mädje and M. Haug, "Typst: A Modern Markup-Based Typesetting System," *Typst Technical Documentation*, v0.15, 2026.],
)
