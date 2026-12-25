      *>--- conformance-case
      *> id: GR-8_8_4_2_1-7
      *> rules: [GR-8.8.4.2.1-7, GR-8.8.4.2.1-p5, GR-8.8.4.2.6-p1,
      *>    GR-8.8.4.2.7-p1, 2014-SR-8.8.4.1.1-7, 2002-SR-8.8.4.1.1-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 GR7 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> AN2: an alphabetic item and a national literal of the same
      *> characters are equal; a compiler that does not convert the
      *> alphabetic operand finds them unequal.
      *> NX, NX2, NA: the national operand is the first one. A compiler
      *> that converts the first operand only shows another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X   PIC X(3) VALUE "AB".
       01 WS-N   PIC N(5) VALUE N"AB".
       01 WS-A   PIC A(4) VALUE "ABCD".
       01 WS-X6  PIC X(6) VALUE "ABCD".
       01 WS-N2  PIC N(3) VALUE N"ABX".
       01 WS-A2  PIC A(4) VALUE "ABCE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-X = WS-N
               DISPLAY "XN EQUAL"
           ELSE
               DISPLAY "XN NOT EQUAL"
           END-IF
           IF WS-A = WS-X6
               DISPLAY "AX EQUAL"
           ELSE
               DISPLAY "AX NOT EQUAL"
           END-IF
           IF WS-X = WS-N2
               DISPLAY "XN2 EQUAL"
           ELSE
               DISPLAY "XN2 NOT EQUAL"
           END-IF
           IF WS-A2 = WS-X6
               DISPLAY "A2X EQUAL"
           ELSE
               DISPLAY "A2X NOT EQUAL"
           END-IF
           IF WS-A = WS-N
               DISPLAY "AN EQUAL"
           ELSE
               DISPLAY "AN NOT EQUAL"
           END-IF
           IF WS-A = N"ABCD"
               DISPLAY "AN2 EQUAL"
           ELSE
               DISPLAY "AN2 NOT EQUAL"
           END-IF
           IF WS-N = WS-X
               DISPLAY "NX EQUAL"
           ELSE
               DISPLAY "NX NOT EQUAL"
           END-IF
           IF WS-N2 = WS-X
               DISPLAY "NX2 EQUAL"
           ELSE
               DISPLAY "NX2 NOT EQUAL"
           END-IF
           IF N"ABCD" = WS-A
               DISPLAY "NA EQUAL"
           ELSE
               DISPLAY "NA NOT EQUAL"
           END-IF
           STOP RUN.
