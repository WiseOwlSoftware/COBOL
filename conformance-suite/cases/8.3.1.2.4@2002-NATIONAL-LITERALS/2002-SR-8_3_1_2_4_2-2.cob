      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_4_2-2
      *> rules: [2002-SR-8.3.1.2.4.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.2 SR2 (National literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC N(3).
       01  WS-LEN  PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N'ABC' TO WS-N
           MOVE FUNCTION LENGTH(N'ABC') TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE FUNCTION LENGTH(WS-N) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF WS-N = N'ABC'
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-N = N'ABD'
               DISPLAY "WRONG"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
