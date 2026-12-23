      *>--- conformance-case
      *> id: smallest-algebraic-numeric-edited
      *> rules: [RV-15.6-T21.77, AR-15.83.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. SMALLEST-ALGEBRAIC requires category numeric
      *> (D-TABLE-21-WIDER-ARGUMENTS). A refusal: WiseOwl refuses the
      *> program at 2023 with COBOL1516; a compiler that accepts it
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11SEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 R PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION SMALLEST-ALGEBRAIC(ED) TO R. *> <<
           STOP RUN.
