      *>--- conformance-case
      *> id: pb7881-argument-no-sign-differs
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7881 - ISO 2023:14.8.2.3.2 (2014:14.8.1.3.2): the formal
      *> parameter and the argument "shall have the same ... USAGE clauses".
      *> The argument's clause has the WITH NO SIGN phrase and the formal
      *> parameter's has not, so the argument's two bytes would be read as
      *> three (2023:13.18.60.4 GR11).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7881FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4) USAGE PACKED-DECIMAL.
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       MAIN-PARA.
           MOVE "BAD" TO R
           IF P = 1234 MOVE "GOOD" TO R END-IF
           GOBACK.
       END FUNCTION PB7881FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881AN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7881FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO A
           DISPLAY PB7881FN(A)
           STOP RUN.
       END PROGRAM PB7881AN.
