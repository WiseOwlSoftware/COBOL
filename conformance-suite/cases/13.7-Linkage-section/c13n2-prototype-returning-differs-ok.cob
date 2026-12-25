      *>--- conformance-case
      *> id: c13n2-prototype-returning-differs-ok
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-2, 2002-SR-13.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-prototype-returning-differs: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2RFK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C13N2RFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2RMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2RFK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2RFK TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM C13N2RMK.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2RDK AS "C13N2RFK".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       P-MAIN.
           MOVE "A" TO R
           GOBACK.
       END FUNCTION C13N2RDK.
