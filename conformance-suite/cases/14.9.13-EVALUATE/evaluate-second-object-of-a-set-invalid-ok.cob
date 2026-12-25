      *>--- conformance-case
      *> id: evaluate-second-object-of-a-set-invalid-ok
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of evaluate-second-object-of-a-set-invalid: the
      *> second object is a literal, a valid operand for comparison with
      *> X and none for the condition N = 5. Both pairs match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVSECOBJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N = 5 ALSO X WHEN TRUE ALSO "A"
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
