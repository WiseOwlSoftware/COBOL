      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_1-2
      *> rules: [2002-GR-8.8.4.1.1.6.1-2, 2014-GR-8.8.4.1.1.6.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.1 GR2 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: "A relation condition shall contain at least one
      *> reference to an operand that is not a literal" (8.8.4.1.1); T4
      *> compares "ABC" with "ABC ", two literals; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPUNEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHORT-A PIC X(3) VALUE "AB".
       01 LONG-B  PIC X(6) VALUE "AB".
       01 SHORT-C PIC X(3) VALUE "ABC".
       01 LONG-D  PIC X(6) VALUE "ABC  D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SHORT-A = LONG-B
               DISPLAY "T1 EQUAL"
           ELSE
               DISPLAY "T1 NOT EQUAL"
           END-IF
           IF LONG-B = "AB"
               DISPLAY "T2 EQUAL"
           ELSE
               DISPLAY "T2 NOT EQUAL"
           END-IF
           IF SHORT-C = LONG-D
               DISPLAY "T3 EQUAL"
           ELSE
               DISPLAY "T3 NOT EQUAL"
           END-IF
           IF SHORT-C = "ABC   "
               DISPLAY "T4 EQUAL"
           ELSE
               DISPLAY "T4 NOT EQUAL"
           END-IF
           STOP RUN.
