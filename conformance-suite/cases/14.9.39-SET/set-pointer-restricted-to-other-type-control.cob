      *>--- conformance-case
      *> id: set-pointer-restricted-to-other-type-control
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-pointer-restricted-to-other-type: both data-
      *> pointers are restricted to the same type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF.
           05  F1 PIC X(4).
       01  T2 IS TYPEDEF.
           05  F2 PIC X(4).
       01  PT1 IS TYPEDEF USAGE POINTER TO T1.
       01  PT2 IS TYPEDEF USAGE POINTER TO T2.
       01  P TYPE PT1.
       01  Q TYPE PT1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO Q
           DISPLAY "DONE".
           STOP RUN.
