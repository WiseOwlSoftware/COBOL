      *>--- conformance-case
      *> id: 2002-GR-8_4_2_3_3-1
      *> rules: [2002-GR-8.4.2.3.3-1, 2014-GR-8.4.2.3.3-1,
      *>    2014-SR-8.4.2.3.2-5, 2002-GR-8.4.2.3.3-6,
      *>    2014-GR-8.4.2.3.3-6, 2002-SR-8.4.2.3.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.3 GR1 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "ABCDEF".
       01 WS-N PIC N(6) USAGE NATIONAL VALUE N"ABCDEF".
       01 WS-P PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A(WS-P:2)
           IF WS-N(WS-P:2) = N"CD"
              DISPLAY "NAT CD"
           ELSE
              DISPLAY "NAT WRONG"
           END-IF
           IF WS-N(5:) = N"EF"
              DISPLAY "NAT EF"
           ELSE
              DISPLAY "NAT WRONG"
           END-IF
           STOP RUN.
