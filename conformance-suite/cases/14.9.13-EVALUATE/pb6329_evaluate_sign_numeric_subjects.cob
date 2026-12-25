*>--- conformance-case
*> id: pb6329_evaluate_sign_numeric_subjects
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1, 2014-SR-14.9.12.2-5,
*>    SR-14.9.13.3-5, 2002-SR-14.8.12.2-5, SR-14.9.13.3-6,
*>    2002-SR-14.8.12.2-8, 2014-SR-14.9.12.2-8]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB6329, the control of pb6329-evaluate-sign-refmod-subject: the screen that refuses a reference-modified
      *> or index data item subject must still admit a numeric data item and an arithmetic expression, whether the
      *> subject is read once or by several WHEN phrases (ISO 1989:2023 14.9.13.3 SR8: a partial-expression is
      *> treated as the condition that results from preceding it by the subject; 8.8.4.7.3 SR1: the operand of a
      *> sign condition is "any single numeric data item ... or any form of arithmetic expression"; 8.8.4.7.4 GR1a
      *> gives the algebraic value test: "true if the value is greater than zero").
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *> EXPECTED VALUES (N1 = -5, N2 = 0, N3 = 7), from the spec:
      *>   A  EVALUATE N1 (one use, first arm)      -5 IS POSITIVE false, -5 IS NEGATIVE true       -> A NEG
      *>   B  EVALUATE N2 (three uses, N2 = 0)      0 IS NEGATIVE false, IS POSITIVE false, IS ZERO true -> B ZERO
      *>   C  EVALUATE N1 + 10 (arithmetic subject) 5 IS POSITIVE true                              -> C POS
      *>   D  EVALUATE N3 WHEN NOT ZERO             7 IS NOT ZERO true                              -> D NOTZERO
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9 VALUE 0.
       01 N3 PIC S9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE N1
              WHEN POSITIVE DISPLAY "A POS"
              WHEN NEGATIVE DISPLAY "A NEG"
           END-EVALUATE
           EVALUATE N2
              WHEN NEGATIVE DISPLAY "B NEG"
              WHEN POSITIVE DISPLAY "B POS"
              WHEN ZERO DISPLAY "B ZERO"
           END-EVALUATE
           EVALUATE N1 + 10
              WHEN POSITIVE DISPLAY "C POS"
              WHEN OTHER DISPLAY "C OTHER"
           END-EVALUATE
           EVALUATE N3
              WHEN NOT ZERO DISPLAY "D NOTZERO"
              WHEN OTHER DISPLAY "D OTHER"
           END-EVALUATE
           STOP RUN.
