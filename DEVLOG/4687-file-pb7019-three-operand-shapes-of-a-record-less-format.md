## Entry 4687 — 2026-12-11 18:24 PST — File PB7019: three operand shapes of a record-less FORMAT file stay refused

PB5578's last slice (wave 20262468, branch `worktree-wf_891da9f2-058-1`) formats the entry of each READ INTO and WRITE FROM
operand of a FORMAT file with no record description entry, and keeps three shapes refused by name (COBOL7344): a
reference-modified operand, a SORT or MERGE transfer of such a file, and a GLOBAL file's operand whose OCCURS DEPENDING ON
count lies outside its entry. §2023:13.18.24.4 GR2 c excludes none of them, so each rejects legal source. Filed as
kb/Work PB7019 (defect, rejects_legal_source), blocked by PB5578 until its branch lands; checked with `cite.py --check`
on §2023:13.18.24.4 GR2 and §2002:13.16.22.3 GR2.

