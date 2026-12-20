      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-4
      *> rules: [2002-SR-14.8.21.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR4 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR4:
      *> all operands national when one is; here all are national. Count
      *> of N"A" in ABACAD is 3. Fault: DISPLAY WS-CNT shows an unedited
      *> numeric item; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC N(6) VALUE N"ABACAD".
       01 WS-PAT PIC N(1) VALUE N"A".
       01 WS-CNT PIC 9(2) VALUE 0.
       01 WS-ED  PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-N TALLYING WS-CNT FOR ALL WS-PAT
           MOVE WS-CNT TO WS-ED
           DISPLAY WS-ED
           INSPECT WS-N REPLACING ALL N"A" BY N"Z"
           IF WS-N = N"ZBZCZD"
              DISPLAY "REPLACED"
           ELSE
              DISPLAY "NOT REPLACED"
           END-IF
           STOP RUN.
