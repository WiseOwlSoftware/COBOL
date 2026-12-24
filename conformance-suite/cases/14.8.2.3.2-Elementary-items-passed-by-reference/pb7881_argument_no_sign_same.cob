      *>--- conformance-case
      *> id: pb7881_argument_no_sign_same
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> accept: {from: 2023}
      *> requires: [A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7881 - ISO 2023:14.8.2.3.2 (2014:14.8.1.3.2): the formal
      *> parameter and the argument "shall have the same ... USAGE clauses".
      *> The control of pb7881-argument-no-sign-differs.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7881FM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4) USAGE PACKED-DECIMAL WITH NO SIGN.
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       MAIN-PARA.
           MOVE "BAD" TO R
           IF P = 1234 MOVE "GOOD" TO R END-IF
           GOBACK.
       END FUNCTION PB7881FM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7881FM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO A
           DISPLAY PB7881FM(A)
           STOP RUN.
       END PROGRAM PB7881AM.
