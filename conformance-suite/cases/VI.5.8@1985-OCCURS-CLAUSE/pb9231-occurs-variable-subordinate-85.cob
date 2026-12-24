      *>--- conformance-case
      *> id: pb9231-occurs-variable-subordinate-85
      *> rules: [1985-SR-VI.5.8.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR1: "The OCCURS clause must not be specified
      *> in a data description entry that: b. Has a variable occurrence
      *> data item subordinate to it."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231O5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 A.
          05 B OCCURS 2 TIMES.
             10 C PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
