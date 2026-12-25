      *>--- conformance-case
      *> id: set-address-restricted-pointer-from-unrestricted
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-address-restricted-pointer-from-unrestricted-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR19. Data-name-1 of the marked SET statement
      *> is a restricted data-pointer, and identifier-6 is a data-
      *> pointer restricted to no type.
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
       01  B TYPE PT1 BASED.
       01  R USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET ADDRESS OF B TO R
           DISPLAY "DONE".
           STOP RUN.
