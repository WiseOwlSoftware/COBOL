      *>--- conformance-case
      *> id: literal-of-two-sign-characters
      *> rules: [1985-SR-IV.4.2.2.2.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: literal-of-two-sign-characters-control
      *>---
      *> §1985:IV.4.2.2.2.2 SR2: "A literal must not contain more than
      *> one sign character."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE +-5 TO X.
           DISPLAY "OK".
           STOP RUN.
