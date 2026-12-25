      *>--- conformance-case
      *> id: 2014-SR-13_10_2-2
      *> rules: [2014-SR-13.10.2-2, SR-13.10.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_10_2-2-control
      *> source-format: fixed
      *>---
      *> §2014:13.10.2 SR2: "Except in a compiler directive,
      *> constant-name-1 may be used anywhere that a format specifies a
      *> literal of the class and category of constant-name-1"
      *> (§2023:13.10.3 SR2 likewise). The marked directive has the
      *> constant-name K in the place of a numeric literal. Fails if
      *> the program is accepted with no diagnostic at the marked
      *> directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDIRF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 1.
<<     >>IF K = 1
       01 Z PIC X.
       >>END-IF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
