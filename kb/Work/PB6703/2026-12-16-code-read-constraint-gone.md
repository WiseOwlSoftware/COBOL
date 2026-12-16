## The code-read constraint is gone (2026-12-16)

The 1985 code-read store and `code_read_landing.py` are removed (owner decision 2026-12-16, kb/Work PB7242), and
PB6510 is retired with them. Whatever this note says about stored code reads, `resite`, a re-read owed or a step
being read-first no longer binds: a move is proven by the design's behavior-neutrality oracle (DESIGN-architecture-review
§4) alone, and any plain implementer can take the step.
