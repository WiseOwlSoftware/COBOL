      *>--- conformance-case
      *> id: subtract_corresponding_pair_of_31_digits
      *> rules: [SR-14.9.44.3-1, 2014-SR-14.9.40.2-1,
      *>    2002-SR-14.8.40.2-1, 2002-FMT-14.8.40.1, FMT-14.9.44.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of subtract-corresponding-composite-of-a-pair:
      *> the composite of the pair K has 20 integer digits and 11 decimal
      *> digits, the 31 that §2023:14.7.7 SR2 permits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOR31.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM SCOR31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOR31S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 K PIC 9(20) VALUE 1.
          05 L PIC 9 VALUE 1.
       01 G2.
          05 K PIC V9(11) VALUE .5.
          05 L PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR CONTINUE
           END-SUBTRACT.
           GOBACK.
       END PROGRAM SCOR31S.
