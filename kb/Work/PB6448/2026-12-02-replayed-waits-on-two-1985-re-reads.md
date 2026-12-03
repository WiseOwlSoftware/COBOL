# PB6448: replayed on main 9da03345c3; it waits on two 1985 code re-reads (wave 20262277 group B)

This file stands beside the note (CLAUDE.md rule 8).

**What was done.** Branch `worktree-wf_0054a8b7-11a-2` carries the predecessor's three commits (from
`worktree-wf_3f84eda1-74d-4`, head 35fa43bc4f) cherry-picked onto main 9da03345c3. It also carries three fixes:
- The citations red that stopped train 20261129T232916Z: the note's line 77 now names the design document for both of
  the sections it cites.
- The conflicts with PB6464's `ValueLiteralScreen` extract and with main's `binder-member-readers.json` are resolved.
- The 2002 row `2002-SR-13.16.58.2-13` was new on main and named the deleted `DataBinder.UsageDeclaration.cs`. It is
  re-sited to `Model/DataItem.cs#IsUnderStrongTypeDeclaration`.

**What blocks the landing.** `python scripts/gate.py --audits-only` is GREEN on every audit except CODE READ LANDING
(`code_read_landing.py`). Two stored 1985 reads name members this change moved with changed text, so `code_reads.py resite`
cannot keep them:
- `1985-SR-VI.5.9.3-1` names `DataBinder.PictureRequired.cs#HasNoSubordinates`. That member was a copy of
  `DataItem.HasSubordinates` and is deleted.
- `1985-GR-VI.5.15.6-4` names `DataBinder.GroupValue.cs#HasGroupValue`. It is now the instance property
  `DataItem.HasGroupValue`.

The remedy is a reader and a refuter re-reading the two rows on this branch, then `code_reads.py import --replace`. That is
the 1985 code-read lane's work: it needs agents, and an implementer does not run them. The behaviour did not change
(`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 9da03345c337, new 768b511d4892) ===`), so each re-read should
confirm the stored verdict at the new location.
