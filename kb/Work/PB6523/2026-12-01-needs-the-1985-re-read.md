# PB6523 — the one-dispatch change deletes members that stored 1985 code reads name; it lands only with their re-read (wave 20262246 group D)

**What was made.** Wave 20262246 group D made the target and then took it back out of the branch, because the landing would be
refused. The patch is kept at `E:\COBOL-coord\scratch\w20262246\w20262246d\pb6523-virtual-verbs.patch`, against main 7307b87f7a
plus the group's PB6518 commit. It does this:

- `FileConnector` declares `WriteOperation`, `RewriteOperation`, `ReadStep`, `DeleteOperation` and an abstract public `StartFirstLast`.
  `KeyedConnector` declares `ReadRandomOperation`. Each organization overrides them.
- The nine organization switches in `FileRegistry` are deleted: `WriteKeyed`, `RewriteKeyed`, `DeleteRecord`,
  `DeleteRecordInStatement`, `ReadKeyedNext`, `ReadKeyed`, `StartFirstLast`'s switch, `ReadFormat1Step`, `WriteAnyOrg` and `RewriteAnyOrg`.
- The governed bodies call the member once. The ungoverned public family goes too (`FileRegistry.WriteKeyed`,
  `RewriteKeyed`, `ReadKeyedNext`, `DeleteRecord`, `ReadKeyed`, `CobolFile.WriteKeyed`). No compiled program calls these. The 13
  test files that called them were rewritten to call the governed entries with no phrase, using the converter
  `convert_calls.py` beside the patch.
- PublicAPI: the removals are `*REMOVED*` lines, and the three `StartFirstLast` declarations are now `override` of the abstract member.

On that tree the solution built 0/0 and the 16 affected test classes passed: `Passed! - Failed: 0, Passed: 297`.

**Why it waits.** `scripts/spec/code_read_landing.py` (kb/Work PB6056) refuses a landing that deletes a member a stored
read names. Five stored 1985 reads name members this change deletes:

- `1985-GR-IX.4.9.4-5` (`FileRegistry.cs#WriteKeyed`)
- `1985-GR-VIII.4.3.4-5` (`FileRegistry.cs#DeleteRecordInStatement`)
- `1985-GR-VIII.4.6.4-7` (`#RewriteAnyOrg`, `#RewriteKeyed`)
- `1985-GR-VIII.4.9.4-13` (`#WriteAnyOrg`)
- `1985-GR-VIII.4.9.4-6` (`#WriteAnyOrg`)

The re-read is the 1985 code-read lane's work: `code_reads.py plan --edition 1985`, a reader and a refuter, then
`import --replace`. This is the same gate that holds PB6520. Keeping the named members as one-line forwarders would only get
past the check, and CLAUDE.md rule 4 forbids forwarders. The 2023 and 2002 inventory rows whose `code-location` names these
members (`GR-14.9.51.4-14`, `GR-14.9.30.4-22`, `GR-14.9.35.4-11`, `GR-14.9.35.4-12`, `2002-GR-14.8.33.3-2`) need their locations
re-pointed in the same landing.
