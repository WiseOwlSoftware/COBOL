      *>--- conformance-case
      *> id: set-up-by-alphanumeric-85
      *> rules: [1985-SR-VI.6.23.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-up-by-alphanumeric-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR3. identifier-3 of the marked SET statement
      *> is not numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       01  N PIC XX VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
<<         SET IX DOWN BY N
           DISPLAY "DONE".
           STOP RUN.
