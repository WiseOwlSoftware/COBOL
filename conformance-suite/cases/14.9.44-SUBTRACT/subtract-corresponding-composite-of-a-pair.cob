      *>--- conformance-case
      *> id: subtract-corresponding-composite-of-a-pair
      *> rules: [SR-14.9.44.3-1, 2014-SR-14.9.40.2-1,
      *>    2002-SR-14.8.40.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: subtract_corresponding_pair_of_31_digits
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR1 c) (§2014:14.9.40.2 SR1 c), §2002:14.8.40.2
      *> SR1 c)): in format 3 the composite of operands is determined "by
      *> using the two corresponding operands for each separate pair of
      *> corresponding items". When native arithmetic is in effect, the
      *> composite of operands "shall not contain more than 31 digits"
      *> (§2023:14.7.7 SR2, §2014:14.7.6, §2002:14.6.6). The pair K has
      *> 20 integer digits and 12 decimal digits: 32 digits. The program
      *> that has the statement is not called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOR32.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM SCOR32.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOR32S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 K PIC 9(20) VALUE 1.
          05 L PIC 9 VALUE 1.
       01 G2.
          05 K PIC V9(12) VALUE .5.
          05 L PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR CONTINUE
           END-SUBTRACT.
           GOBACK.
       END PROGRAM SCOR32S.
