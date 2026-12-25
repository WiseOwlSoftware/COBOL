      *>--- conformance-case
      *> id: set-address-restricted-pointer-from-unrestricted-control
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-address-restricted-pointer-from-unrestricted:
      *> data-name-1 is a data-pointer that is restricted to no type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF.
           05  F1 PIC X(4).
       01  T2 IS TYPEDEF.
           05  F2 PIC X(4).
       01  PT1 IS TYPEDEF USAGE POINTER TO T1.
       01  PT2 IS TYPEDEF USAGE POINTER TO T2.
       01  B USAGE POINTER BASED.
       01  R USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET ADDRESS OF B TO R
           DISPLAY "DONE".
           STOP RUN.
