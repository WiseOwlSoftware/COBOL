      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-3
      *> rules: [2002-SR-13.16.22.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.2 SR3 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3
      *> forbids index items only in records 'associated with a file
      *> description entry in which a FORMAT clause is specified'; FD F1
      *> has none, and DISPLAY N shows unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTIDX.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 FORMAT CHARACTER DATA.
       01 F1-REC.
          05 F1-TXT PIC X(4).
          05 F1-NUM PIC 9.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-TXT PIC X(4) VALUE "ABCD".
          05 WS-NUM PIC 9 VALUE 3.
       01 WS-ED PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           WRITE F1-REC FROM WS-REC
           CLOSE F1
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-TXT
           DISPLAY WS-ED
           STOP RUN.
