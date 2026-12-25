      *>--- conformance-case
      *> id: 2014-SR-13_18_12_2-2-3
      *> rules: [SR-13.18.12.3-2, 2014-SR-13.18.12.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_12_2-2-3-control
      *> requires: [A.4.4, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR2: "Identifier-1 shall reference an
      *> alphanumeric data item that shall not be an
      *> occurs-depending-on group item, a variable-length group, or a
      *> dynamic-length elementary item." §2014:13.18.12.2 SR2 says the
      *> same.
      *> G is a variable-length group because a dynamic-capacity table
      *> is subordinate to it (§2023:8.5.1.12). A compiler that looks
      *> for a dynamic-length elementary item only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEDCT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "codedct.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  G.
           05  A PIC X.
           05  T PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 5.
       REPORT SECTION.
<<     RD  R1 CODE IS G.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
