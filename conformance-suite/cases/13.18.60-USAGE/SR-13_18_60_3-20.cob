      *>--- conformance-case
      *> id: SR-13_18_60_3-20
      *> rules: [SR-13.18.60.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR20 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATUSAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N1  PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01  WS-N2  PIC N(4) VALUE N"WXYZ".
       01  WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-N1 = N"ABC"
               DISPLAY "N1 EQUAL"
           ELSE
               DISPLAY "N1 NOT EQUAL"
           END-IF
           MOVE FUNCTION LENGTH(WS-N1) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF WS-N2 = N"WXYZ"
               DISPLAY "N2 EQUAL"
           ELSE
               DISPLAY "N2 NOT EQUAL"
           END-IF
           MOVE FUNCTION LENGTH(WS-N2) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
