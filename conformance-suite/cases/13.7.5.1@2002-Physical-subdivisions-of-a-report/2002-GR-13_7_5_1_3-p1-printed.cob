      *>--- conformance-case
      *> id: 2002-GR-13_7_5_1_3-p1-printed
      *> rules: [2002-GR-13.7.5.1.3-p1, 2014-GR-13.8.5.1.3-p1,
      *>    GR-13.8.6.2.3-p1, 2002-SR-13.7.4-p2, 2014-SR-13.8.4-p2,
      *>    SR-13.8.5-p2, GR-13.8.6.3-p1, 2002-GR-13.7.5.2-p1,
      *>    2002-GR-13.7.3-p1, GR-13.8.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> output-file: {name: W6RPTI.TXT, expected: 2002-GR-13_7_5_1_3-p1-printed.rpt}
      *>---
      *> §2002:13.7.5.1.3 p1: each printable item, or adjacent set of
      *> printable items, is defined by an elementary entry with a COLUMN
      *> clause, its value comes from a SOURCE, SUM or VALUE clause, and
      *> unprintable items (no COLUMN, no LINE) may feed printable ones.
      *> COLUMN 1 11 defines two adjacent items of one SOURCE, so each
      *> detail line holds the value twice, at columns 1 and 11. U has no
      *> COLUMN, prints nothing, and is summed (5 + 9) into the final
      *> footing. The second line of DL has zero printable items, so an
      *> empty line follows each detail line. The report file is judged,
      *> not the standard output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6RPTI.
      *> 2002-GR-13.7.5.1.3-p1: one elementary entry with COLUMN 1 11
      *> defines an adjacent set of two printable items; U, with no
      *> COLUMN or LINE clause, is an unprintable item from which the
      *> printable SUM item is derived. Expected: the REPORT FILE
      *> W6RPTI.TXT holds the lines of the .rpt sidecar (no DISPLAY).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "W6RPTI.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W  PIC XX.
       01  N  PIC 99.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DL TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 11 PIC XX SOURCE W.
               10  U PIC 99 SOURCE N.
           05  LINE PLUS 1.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC 9(4) SUM U.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "AB" TO W  MOVE 5 TO N  GENERATE DL
           MOVE "CD" TO W  MOVE 9 TO N  GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
