      *>--- conformance-case
      *> id: pb9231-justified-blank-when-zero-85
      *> rules: [1985-SR-VI.5.6.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be specified
      *> for any data item described as numeric or for which editing is
      *> specified." A is a numeric item whose BLANK WHEN ZERO clause
      *> makes it numeric edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231J4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) BLANK WHEN ZERO JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
