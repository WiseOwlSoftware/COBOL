      *>--- conformance-case
      *> id: c13n2-function-formal-receiving
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-function-formal-receiving-ok
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR5: "A formal parameter of a function shall not be
      *> used as a receiving operand." (§2002:13.6.2 SR5 and §2014:13.7.2
      *> SR5 say the same.)
      *> The function moves a literal to its formal parameter P-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2FF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-X PIC X.
       01 P-R PIC X.
       PROCEDURE DIVISION USING P-X RETURNING P-R.
       P-MAIN.
<<         MOVE "Z" TO P-X
           MOVE P-X TO P-R
           GOBACK.
       END FUNCTION C13N2FF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2FF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2FF(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM C13N2FM.
