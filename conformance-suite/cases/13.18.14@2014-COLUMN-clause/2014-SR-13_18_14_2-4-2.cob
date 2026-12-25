      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-4-2
      *> rules: [SR-13.18.14.3-4, 2014-SR-13.18.14.2-4,
      *>    2002-SR-13.16.14.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_14_2-4-2-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR4: "The keyword ARE may be specified only
      *> if COLUMNS, COLS, or NUMBERS is specified." §2002:13.16.14.2
      *> SR4 and §2014:13.18.14.2 SR4 say the same.
      *> ARE follows the singular NUMBER. A compiler that refuses ARE
      *> only where it follows the word COLUMN accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colare.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMN NUMBER ARE 3 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
