      *>--- conformance-case
      *> id: 2002-GR-13_3_4_3-4
      *> rules: [2002-GR-13.3.4.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4.3 GR4 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What logical record structure (record length,
      *> line/page control representation) must the file named in a
      *> REPORT clause have, and how can a program observe it? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWFDOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9(4).
       REPORT SECTION.
       RD  RPT-A.
       01  DTL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A
           MOVE PAGE-COUNTER OF RPT-A TO WS-PC
           DISPLAY WS-PC
           GENERATE DTL-LINE
           TERMINATE RPT-A
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
