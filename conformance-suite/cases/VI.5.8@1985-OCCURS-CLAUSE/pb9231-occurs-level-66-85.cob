      *>--- conformance-case
      *> id: pb9231-occurs-level-66-85
      *> rules: [1985-SR-VI.5.8.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR1: "The OCCURS clause must not be specified
      *> in a data description entry that: a. Has a level-number of 01,
      *> 66, 77, or 88".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231O4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 B PIC X.
          05 C PIC X.
       66 D RENAMES B THRU C OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
