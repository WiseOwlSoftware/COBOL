      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8_1-2
      *> rules: [2002-GR-8.8.4.1.1.8.1-2, 2014-GR-8.8.4.1.1.8.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.8.1 GR2 (Comparison of national operands). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-LONG  PIC N(4) VALUE N"AB".
       01 N-OTHER PIC N(4) VALUE N"ABXY".
       01 N-SHORT PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
           IF N-SHORT = N-LONG
               DISPLAY "EQUAL 1"
           ELSE
               DISPLAY "NOT EQUAL 1"
           END-IF
           IF N-SHORT = N-OTHER
               DISPLAY "EQUAL 2"
           ELSE
               DISPLAY "NOT EQUAL 2"
           END-IF
      *> The shorter operand on the right of the relation. A compiler
      *> that extends the left one alone, or cuts it, fails.
           IF N-LONG = N-SHORT
               DISPLAY "EQUAL 3"
           ELSE
               DISPLAY "NOT EQUAL 3"
           END-IF
           IF N-OTHER = N-SHORT
               DISPLAY "EQUAL 4"
           ELSE
               DISPLAY "NOT EQUAL 4"
           END-IF
           STOP RUN.
