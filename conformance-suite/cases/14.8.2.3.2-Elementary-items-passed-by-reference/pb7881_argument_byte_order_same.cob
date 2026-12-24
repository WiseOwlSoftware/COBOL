      *>--- conformance-case
      *> id: pb7881_argument_byte_order_same
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7881 - ISO 2023:14.8.2.3.2 (2014:14.8.1.3.2): the formal
      *> parameter and the argument "shall have the same ... USAGE clauses".
      *> The control of pb7881-argument-byte-order-differs: the same phrase
      *> in both descriptions.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7881FS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       MAIN-PARA.
           MOVE "BAD" TO R
           IF P = 1 MOVE "GOOD" TO R END-IF
           GOBACK.
       END FUNCTION PB7881FS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7881AS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7881FS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO A
           DISPLAY PB7881FS(A)
           STOP RUN.
       END PROGRAM PB7881AS.
