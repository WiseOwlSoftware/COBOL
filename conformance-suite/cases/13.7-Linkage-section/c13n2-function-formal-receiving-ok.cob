      *>--- conformance-case
      *> id: c13n2-function-formal-receiving-ok
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-function-formal-receiving: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2FFK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-X PIC X.
       01 P-R PIC X.
       PROCEDURE DIVISION USING P-X RETURNING P-R.
       P-MAIN.
           CONTINUE
           MOVE P-X TO P-R
           GOBACK.
       END FUNCTION C13N2FFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2FMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2FFK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2FFK(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM C13N2FMK.
