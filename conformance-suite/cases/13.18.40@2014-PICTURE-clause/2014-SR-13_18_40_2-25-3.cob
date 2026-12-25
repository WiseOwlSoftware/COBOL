      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-25-3
      *> rules: [2014-SR-13.18.40.2-25, 2002-SR-13.16.38.2-24]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-13_18_40_2-25-3-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR25 (§2002:13.16.38.2 SR24): no more than one
      *> of a string of two or more +, a string of two or more -, a
      *> string of two or more currency symbols, a string of * and a
      *> string of Z may be specified. The character-string has two -
      *> and two currency symbols.
      *> The control has one -, which is no such string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTWOFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC --$$9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
