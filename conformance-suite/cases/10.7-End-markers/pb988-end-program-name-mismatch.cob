      *>--- conformance-case
      *> id: pb988-end-program-name-mismatch
      *> rules: [SR-10.7.3-2, 2014-SR-10.7.2-2, 2002-SR-10.6.2-2,
      *>    1985-SR-X.2.5.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb988-end-program-name-mismatch-control
      *> source-format: fixed
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR2:
      *>   "Program-name-1 shall be identical to the program-name
      *>   declared in a preceding PROGRAM-ID paragraph."
      *>   cite.py: OK  10.7.3 2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988A.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RAN".
           STOP RUN.
<<     END PROGRAM PB988Z.
