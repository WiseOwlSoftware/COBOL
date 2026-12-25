      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-7
      *> rules: [2002-SR-8.8.4.1.1-7, 2014-SR-8.8.4.1.1-7, 2014-GR-8.8.4.1.1.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1 SR7 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR7TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(2) VALUE "AB".
       01 WS-A PIC A(2) VALUE "AB".
       01 WS-N PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
           IF WS-X = WS-N
               DISPLAY "EQ1"
           ELSE
               DISPLAY "NE1"
           END-IF
           IF WS-A = WS-N
               DISPLAY "EQ2"
           ELSE
               DISPLAY "NE2"
           END-IF
           IF WS-A = WS-X
               DISPLAY "EQ3"
           ELSE
               DISPLAY "NE3"
           END-IF
           STOP RUN.
