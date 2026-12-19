      *>--- conformance-case
      *> id: 2002-GR-13_13_3-2
      *> rules: [2002-GR-13.13.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.3 GR2 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR2: USAGE, PICTURE, BLANK WHEN ZERO and
      *> JUSTIFIED clauses are the same clauses as those of a data
      *> description entry and shall obey their syntax and general
      *> rules; what the text leaves to the implementor, which this test
      *> does not show: The test reads the report's print file back
      *> through a second FD. How a report line and its implied
      *> advancing are laid out on the medium is left open:
      *> 'BEFORE/AFTER ADVANCING ... is dependent upon a device capable
      *> of vertical positioning' (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGCLAUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM          PIC 9(4) VALUE 0.
       01  WS-TXT          PIC X(2) VALUE "AB".
       01  WS-AMT          PIC 9(3)V99 VALUE 12.50.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1  PIC 9(4) SOURCE WS-NUM BLANK WHEN ZERO.
           05 COLUMN 6  PIC X(5) JUSTIFIED RIGHT SOURCE WS-TXT.
           05 COLUMN 12 PIC ZZ9.99 SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE 7 TO WS-NUM
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "RGCLAUSE DONE"
           STOP RUN.
