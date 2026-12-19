      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-1
      *> rules: [2002-GR-13.16.29.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.29.3 GR1 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> VALIDATE SR: an entry subordinate to identifier-1 shall not
      *> contain a VALIDATE-STATUS clause referencing identifier-1 or an
      *> item subordinate to it; WS-F is inside WS-REC; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC 99 INVALID WHEN WS-A > 50.
       01 WS-FLAGS.
          05 WS-F PIC X VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO WS-F
           MOVE 75 TO WS-A
           DISPLAY WS-F
           VALIDATE WS-REC
           DISPLAY WS-F
           MOVE "N" TO WS-F
           MOVE 25 TO WS-A
           VALIDATE WS-REC
           DISPLAY WS-F
           STOP RUN.
