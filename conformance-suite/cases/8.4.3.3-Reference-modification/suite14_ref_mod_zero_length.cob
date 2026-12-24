      *>--- conformance-case
      *> id: suite14_ref_mod_zero_length
      *> rules: [2002-GR-8.4.2.3.3-5, 2014-GR-8.4.2.3.3-5,
      *>    GR-8.4.3.3.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.3.3 GR5 c (§2002:8.4.2.3.3 GR5 c): "The evaluation
      *> of length shall result in a positive nonzero integer."
      *> §2023:8.4.3.3.4 GR5 c has the same rule while no
      *> REF-MOD-ZERO-LENGTH directive is ON.
      *> The length of the first reference is the value 0 of Z, so
      *> EC-BOUND-REF-MOD exists and the declarative displays its name.
      *> The second has the length 2.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8037A22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "ABCDEF".
       01  R PIC X(3).
       01  Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE X (1:Z) TO R
           ADD 2 TO Z
           MOVE X (1:Z) TO R
           DISPLAY R
           STOP RUN.
