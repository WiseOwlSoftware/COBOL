- **D-SORT-IMPLICIT-TRANSFERS — The SORT/MERGE implicit transfers after an unsuccessful as-if OPEN, READ, WRITE or CLOSE (§2023:14.9.40.4 GR12,
  GR15, GR17; §2023:14.9.24.4 GR7, GR12; §2023:9.1.13.1; §2023:14.6.13.1.3 GR2)**: the USE procedure runs first, then the verb's
  rule disposes of the status — **terminate the statement, bypass the file, or continue** — from ONE table
  (`SortTransferEmitter.RuleFor`). Four points the standard leaves to a reading: **(a) a FATAL status the verb's rules do
  not name terminates the statement.** §2023:9.1.13.1: if the implementor continues the run unit (WiseOwl COBOL does, with
  checking off, when the file has a FILE STATUS clause or a USE procedure applies — A.1 item 103 in §7; with neither,
  the as-if statement ends the run unit exactly as the explicit one does, before this table is read), "control is transferred to the end of the statement that produced the fatal exception condition
  unless the rules for that statement define other behavior" — and the statement is the SORT/MERGE, since the
  as-if statement is not one the program wrote (§2023:14.9.33.4 GR2a.1). With EC-I-O checking ON the same holds:
  §2023:14.6.13.1.3 GR2 ("If the executed statement is a MERGE or SORT statement, then the rules for those statements
  apply") precedes the run-unit termination of 5)/7). So a SORT whose USING file is missing ('35') or whose GIVING
  write fails '71' ends there and runs none of the remaining implicit functions. One fatal status is not in this
  default: **the '48' of a GIVING WRITE and the '42' of a GIVING CLOSE on a connector the implicit OPEN left unopened.**
  The statement reaches them only after an OPEN exception its own rules set aside. For a nonfatal one ('61', a sharing
  conflict) §2023:14.9.40.4 GR15 has "the SORT statement continues" and §2023:14.9.24.4 GR12a has the file connector
  "processed as if the exception did not exist", while a fatal one terminates the SORT, or bypasses the file of a MERGE. If
  the statement ended at the first '48' or '42', the nonfatal OPEN would end it as the fatal one does, and the other
  GIVING files would lose the records that GR15 and GR12 write to each file. These are "rules for that statement" that
  "define other behavior", so each such status runs its USE procedure and the statement goes on (kb/Work PB7720). The
  USING half has no such exception: SORT GR12 b) ends the statement on a fatal READ in its own words, and a MERGE with an
  unread file has no complete result to go on to. **(b) SORT GR12 b)'s "If a fatal exception condition exists for file-name-1"** reads as the USING
  file (file-name-2): the sort file has no I-O status, and the same paragraph's "at end condition exists for
  file-name-1" has the same slip; the reading agrees with (a) either way. **(c) "an exception condition exists"
  means an UNSUCCESSFUL status** (first character not '0'): a successful '0x' — an OPTIONAL file's '05' — runs no USE
  procedure (§2023:14.9.49.4 GR6) and leaves the connector usable, so it never terminates a transfer. **(d) a terminated
  statement performs NONE of its remaining implicit functions** — "control is transferred to the end of the
  statement" — so no further record is transferred and no further file opened. **A terminated SORT leaves no USING or GIVING file open**:
  "When this phase terminates, the file referenced by file-name-2 is not in an open mode" (§2023:14.9.40.4 GR9 a), and c) says the
  same of file-name-3; §1985:XI.4.4.4 GR6, §2002:14.8.36.3 GR8 and §2014:14.9.36.3 GR9 have both sentences. So the end of the statement closes the file that the terminated transfer
  had opened (`CobolSort.TransferOpened`, `CobolSort.Close`). That close runs no USE procedure and stores no I-O status: the FILE STATUS data item keeps
  the status that terminated the statement. **A terminated MERGE leaves the file OPEN** and the program may CLOSE it: the MERGE
  rules have no such sentence and ask for the close only after GR6's sequence error, "all files associated with the MERGE
  statement are closed". A file whose OPEN failed was never opened. The specific rules that override (a) are MERGE
  GR7 a) (a nonfatal USING OPEN terminates unless a USE procedure completes normally), GR12 a) (a fatal GIVING OPEN
  followed by a USE that completes normally BYPASSES that file — the other GIVING files are still written), GR12 b)
  (any WRITE exception continues only after a USE that completes normally) and both verbs' write-boundary paragraph
  (the file is closed and the statement goes on). (golden `conformance:cases/14.9.40-SORT/pb993_sort_merge_transfer_termination`; the other GIVING file after a sharing conflict: `pb7720_giving_open_conflict_other_file_written`; (d) for a MERGE GIVING an indexed file: golden `pb6755-merge-giving-failed-write-leaves-open-2002`; (d) for a SORT: `conformance-suite/wiseowl/cases/14.9.40-SORT/pb9345_sort_terminated_by_a_read_closes_the_using_file` and `pb9345_sort_terminated_by_a_write_closes_the_giving_file`.)
  Records that a GIVING or USING transfer loses, and of which neither a USE procedure nor a FILE STATUS item tells, are reported on standard error (D-LOST-RECORDS).
  **(e) COBOL-85 (VCR row 7.139, `DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer`).** The 1985 text is judged on its own: §1985:XI.4.1.4 GR11 (MERGE GIVING) and §1985:XI.4.4.4 GR12 (SORT GIVING) perform the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR procedures are executed" and print no sentence that terminates the statement; MERGE GR12 b)'s "otherwise the MERGE statement is terminated" and GR7 a)'s nonfatal-OPEN termination begin at §2002:14.8.23.3 GR12b and GR7a. A nonfatal (class 2, invalid key) status leaves the as-if WRITE "unsuccessful and the file is not affected" (§1985:IX.1.3.5), so at `--std 85` the MERGE goes on writing the merged records (GR11b) and closes the file as if by CLOSE (GR11c), with or without a USE procedure. ⚠ **IMPLEMENTOR CHOICE:** with no USE procedure the 1985 text says only that one "must be associated" (§1985:IX.1.3.5 GR3) and defines nothing for its absence; continuing is the reading kb/Work PB5591 records for every 1985 I-O statement (docs/conformance/3.5, "continues with the next executable statement, as after any other status"). A critical status (§1985:IX.1.3.4: 3x, 4x and the implementor's critical 9x) is the implementor's by the text ("the implementor determines what action is taken"), and keeps the dispositions of (a) to (d) and the specific rules, the later editions' (CLAUDE.md rule 1 precedence). Goldens `XI.4.1@1985-MERGE-STATEMENT/pb6755-merge-giving-failed-write-closes-85` (no USE; the SORT GIVING sibling too) and `pb6755-merge-giving-failed-write-use-85` (a USE procedure that returns).
