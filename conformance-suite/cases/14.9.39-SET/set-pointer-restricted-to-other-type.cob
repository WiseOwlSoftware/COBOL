      *>--- conformance-case
      *> id: set-pointer-restricted-to-other-type
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19,
      *>    GR-13.18.60.4-23, 2014-GR-13.18.60.3-22, 2002-GR-13.16.58.3-15]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Syntax rule 19 of the SET statement refuses the address that this rule keeps out of the pointer."}
      *> control: set-pointer-restricted-to-other-type-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR19. The receiver and the sender of the marked
      *> SET statement are restricted data-pointers of different types.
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
       01  Q TYPE PT2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET P TO Q
           DISPLAY "DONE".
           STOP RUN.
