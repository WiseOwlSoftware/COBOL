      *>--- conformance-case
      *> id: pb7881-argument-byte-order-differs
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7881 - ISO 2023:14.8.2.3.2 (2014:14.8.1.3.2): the formal
      *> parameter and the argument "shall have the same ... USAGE clauses".
      *> The argument's clause says HIGH-ORDER-RIGHT and the formal
      *> parameter's HIGH-ORDER-LEFT, so the function would read the bytes
      *> of 1.0 in the wrong order.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7881FB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       MAIN-PARA.
           MOVE "BAD" TO R
           IF P = 1 MOVE "GOOD" TO R END-IF
           GOBACK.
       END FUNCTION PB7881FB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881AB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7881FB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO A
           DISPLAY PB7881FB(A)
           STOP RUN.
       END PROGRAM PB7881AB.
