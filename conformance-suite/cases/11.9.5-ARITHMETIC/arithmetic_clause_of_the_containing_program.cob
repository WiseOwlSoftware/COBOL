      *>--- conformance-case
      *> id: arithmetic_clause_of_the_containing_program
      *> rules: [GR-11.9.5.2-4]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:11.9.5.2 GR4: "If the ARITHMETIC clause is not
      *> specified in this source element or a containing source
      *> element, it is as if the ARITHMETIC clause were specified
      *> with the NATIVE phrase." Here a containing source element has
      *> it: the outer program says STANDARD-DECIMAL, the program in
      *> it has no OPTIONS paragraph and the one in that program has
      *> none either. So their arithmetic is not native. FUNCTION SQRT
      *> gives "the exact square root of argument-1 rounded to 34
      *> digits" (§2023:15.84.4 RV2), and 30 decimal places are
      *> stored. Fails if a contained program without the clause has
      *> the NATIVE arithmetic, whose square root is the
      *> implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5ARO.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "X5ARI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5ARI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9V9(30).
       01  E PIC 9.9(30).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION SQRT (2)
           MOVE R TO E
           DISPLAY E
           CALL "X5ARD"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5ARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9V9(30).
       01  E PIC 9.9(30).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION SQRT (3)
           MOVE R TO E
           DISPLAY E
           EXIT PROGRAM.
       END PROGRAM X5ARD.
       END PROGRAM X5ARI.
       END PROGRAM X5ARO.
