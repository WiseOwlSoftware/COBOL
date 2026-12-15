## Five 1985 tests credit 16 of the 39 owed format points of the III-IV, VI.6, VII and XIII slices

kb/Work PB7198, under PB7194. Account 2, 1985 content, tests only: no compiler file changed.

The points owed in PB7028, PB7030, PB7031 and PB7034 were 39 (III-IV 21, VI.6 8, VII 3, XIII 7). Five tests, each
derived from the general format and the rules that decide its output, now credit 16 of them:

- `pb7198_comment_entry_repeated_85` (IV.6.1.3.1): DATE-WRITTEN and SECURITY with comment-entries on several lines, 2 points.
- `pb7198_empty_communication_and_report_sections_85` (IV.6.3.2.2.1): COMMUNICATION SECTION and REPORT SECTION written with no
  entry, 2 points.
- `pb7198_inspect_replacing_before_and_after_85` (VI.6.18.2 format 3): AFTER and BEFORE after one BY, in both orders, and the
  repeated `literal BY literal` pair, 1 point; the expected text and the tally come from §1985:VI.6.18.4 GR8b, GR8c, GR14, GR17.
- `pb7198_search_all_conditions_85` (VI.6.22.2 format 2): three conditions joined by two ANDs with IS and TO each written and left
  out, 4 points; found elements and AT END from §1985:VI.6.22.4 GR3, GR4, GR6.
- `pb7198_report_file_value_of_85` (XIII.3.2.2): report-file FDs with VALUE OF in four forms and CODE-SET with and without IS,
  7 points; the I-O status 00 from §1985:VII.1.3.5 GRL2.1a.

Points by slice, before and after: PB7028 21 to 17, PB7030 8 to 3, PB7031 3 to 3, PB7034 7 to 0; the suite's points term 324
to 308. GnuCOBOL 3.2.0 gives each test PASS (recorded). WiseOwl's in-process runner passes all five.

The 23 points left each fail for a reason in the catalog or the standard, argued in kb/Work PB7198: the format tree of
IV.4.3.8.2.2 reads its braces as words (11); the FUNCTION arm of IV.4.3.8.4.2 sits in a `dataReference` frame (4) and the
`reference-modifier` operand of IV.4.3.8.3.2 and IV.4.3.8.5.2 is one token where the parse gives five (2); ENTER's language is the
implementor's (3); the RECORD DELIMITER tree has literal parentheses and its operands are a reel-device element and an
implementor-name (3).
