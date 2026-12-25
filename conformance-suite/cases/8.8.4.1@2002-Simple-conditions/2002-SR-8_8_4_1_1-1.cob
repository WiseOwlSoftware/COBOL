      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-1
      *> rules: [2002-SR-8.8.4.1.1-1, 2014-SR-8.8.4.1.1-1]
      *> accept: [2002, 2014]
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1 SR1 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3)V9 VALUE 12.5.
       01 B PIC S9(5) BINARY VALUE 12.
       01 C PIC 99V99 PACKED-DECIMAL VALUE 12.50.
       01 D PIC S9(3) VALUE -7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A > B
               DISPLAY "A GT B"
           ELSE
               DISPLAY "A NOT GT B"
           END-IF
           IF A = C
               DISPLAY "A EQ C"
           ELSE
               DISPLAY "A NE C"
           END-IF
           IF D < B
               DISPLAY "D LT B"
           ELSE
               DISPLAY "D NOT LT B"
           END-IF
           IF B = 12.00
               DISPLAY "B EQ LIT"
           ELSE
               DISPLAY "B NE LIT"
           END-IF
           STOP RUN.
