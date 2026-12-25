      *>--- conformance-case
      *> id: g2-function-prototype-not-in-repository-control
      *> rules: [2002-SR-8.4.2.2.2-3, 2014-SR-8.4.2.2.2-3,
      *>    SR-8.4.3.2.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-function-prototype-not-in-repository:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2NDBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X   PIC 9(4).
       01  R   PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2.
           GOBACK.
       END FUNCTION G2NDBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NRM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2NDBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(4) VALUE 21.
       01  W   PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION G2NDBL (A).
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM G2NRM-C.
