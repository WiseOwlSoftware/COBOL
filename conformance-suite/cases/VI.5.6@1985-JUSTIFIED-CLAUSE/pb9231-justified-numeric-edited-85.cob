      *>--- conformance-case
      *> id: pb9231-justified-numeric-edited-85
      *> rules: [1985-SR-VI.5.6.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be specified
      *> for any data item described as numeric or for which editing is
      *> specified." ZZ9 is a numeric edited item: editing is specified
      *> for it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231J2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC ZZ9 JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
