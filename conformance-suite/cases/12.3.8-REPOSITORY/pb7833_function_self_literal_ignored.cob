      *>--- conformance-case
      *> id: pb7833_function_self_literal_ignored
      *> rules: [SR-12.3.8.3-11, 2014-SR-12.3.7.2-11,
      *>    2002-SR-12.2.7.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR11 (§2014:12.3.7.2,
      *> §2002:12.2.7.2): a specifier of the function that contains it
      *> is ignored, so its literal, which names no function, breaks no
      *> rule. 3 + 2 + 1 + 0 = 6: SIX.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7833F4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7833F4 AS "NOWHERE-EXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       01 R PIC 99.
       PROCEDURE DIVISION USING N RETURNING R.
           IF N = 0 MOVE 0 TO R
           ELSE COMPUTE R = N + FUNCTION PB7833F4(N - 1).
       END FUNCTION PB7833F4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7833F4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           IF FUNCTION PB7833F4(3) = 6
           DISPLAY "SIX" ELSE DISPLAY "BAD" END-IF
           STOP RUN.
       END PROGRAM PB7833M7.
