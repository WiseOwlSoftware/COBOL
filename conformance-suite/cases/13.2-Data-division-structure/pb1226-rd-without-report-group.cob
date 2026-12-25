*>--- conformance-case
*> id: pb1226-rd-without-report-group
*> rules: [FMT-13.2.1, FMT-13.8.2, GR-13.8.1-p1, SR-13.8.4-p2,
*>    2014-FMT-13.2.1, 2014-SR-13.8.3-p2, 2014-GR-13.8-p1,
*>    2014-FMT-13.8.1,
*>    2002-SR-13.7.3-p2, 2002-GR-13.7-p1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "the RD entry is followed by no 01 entry, which the source text alone shows"}
*> control: pb1226-rd-without-report-group-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> kb/Work PB1226/PB1287 - ISO 13.8.4: "An RD entry shall be followed by one
      *> or more report group description entries."
      *>   cite.py: OK  13.8.4  (Report description entry)
      *> 13.8.2 prints the list after a report description entry as a brace group
      *> with an ellipsis, so it is one or more at every edition. This RD is
      *> followed by NOTHING, so the program describes no report group at all;
      *> before the rule was screened it compiled clean and ran.
      *> No edition changes the rule (Annex E has no change to 13.8.4), so all
      *> four editions reject, with COBOL2708 (the sort-merge twin's "one or
      *> more record description entries" is COBOL1837).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226N1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
