      *>--- conformance-case
      *> id: 2002-SR-13_16_29_2-1
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.29.2 SR1 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> INVALID WHEN condition-1: "Z" and 99 are literals, not
      *> conditions, so the entries are not valid 2002 syntax. DISPLAY
      *> WS-NUM shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-CODE PIC X VALUE "A"
                INVALID WHEN WS-CODE = "Z".
          05 WS-NUM  PIC 9(2) VALUE 42
                INVALID WHEN WS-NUM = 99.
       01 WS-OUT PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-CODE
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           MOVE "Z" TO WS-CODE
           DISPLAY WS-CODE
           STOP RUN.
