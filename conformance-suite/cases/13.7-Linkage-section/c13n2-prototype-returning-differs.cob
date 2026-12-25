      *>--- conformance-case
      *> id: c13n2-prototype-returning-differs
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-2, 2002-SR-13.6.2-2, 2002-SR-10.5.2-3, 2014-SR-10.6.2-3, SR-10.6.2-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the returning item's entry in the prototype C13N2RF and its entry in the definition, which give it different lengths"}
      *> control: c13n2-prototype-returning-differs-ok
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR2: "The description of the formal parameters and
      *> the returning item that appear in the linkage section of a
      *> function prototype or a program prototype shall match the
      *> description of the formal parameters and the returning item in the
      *> corresponding function definition or program definition,
      *> respectively." (§2002:13.6.2 SR2 and §2014:13.7.2 SR2 say the
      *> same.)
      *> This leg: the returning item of a function prototype and that of
      *> its definition differ in length.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2RF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C13N2RF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2RF TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM C13N2RM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2RD AS "C13N2RF".
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
       P-MAIN.
           MOVE "A" TO R
           GOBACK.
       END FUNCTION C13N2RD.
