## Entry 4591 — 2026-12-09 15:04 PST — PB6973: code comments carry no change history (mechanical pass)

The owner ruled that code comments carry no change history. `scripts/comment_history.py` lists every history mark in a
comment or docstring (dates, wave and run numbers, review round ids, "used to", ids of defect or analysis notes), proves
a rewrite comment-only (Python: the AST without docstrings; C#: the code with comments removed, by `csharp_lexer`), and
strips parenthetical pointer lists mechanically, keeping one pointer when the list names a decision note.

Measured before: 33,634 marks in 2,971 files. This landing: the pilot by hand on `scripts/spec/cite.py` and
`audit_code_citations.py` plus the mechanical pass over every file no unmerged branch edits; `same` GREEN on all 1,995
changed files. After: 24,383 marks (scripts 4,748, src 14,341, tests 5,294), the prose rewrites to follow by directory.

