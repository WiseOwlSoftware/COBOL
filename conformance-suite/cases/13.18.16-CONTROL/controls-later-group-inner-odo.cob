      *>--- conformance-case
      *> id: controls-later-group-inner-odo
      *> rules: [SR-13.18.16.3-5, 2014-SR-13.18.16.2-5,
      *>    2002-SR-13.16.15.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: controls-later-group-inner-odo-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR5: "The entry specified by data-name-1
      *> shall not have an occurs-depending table subordinate to it."
      *> (§2014:13.18.16.2 SR5 says the same, §2002:13.16.15.2 SR5 says
      *> "shall not have a variable-occurrence entry subordinate to
      *> it".)
      *> The first operand of the clause, W-A, complies. The second, G,
      *> has the table T, which is not immediately subordinate to it
      *> but to its group H. A compiler that checks the first operand
      *> only, or only the entries immediately below the group, accepts
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLODO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctlodo.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  N PIC 9 VALUE 2.
       01  G.
           05  H.
               10  T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       REPORT SECTION.
<<     RD  R1 CONTROLS ARE W-A G PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
