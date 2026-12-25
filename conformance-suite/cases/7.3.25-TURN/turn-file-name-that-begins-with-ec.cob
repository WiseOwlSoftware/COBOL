      *>--- conformance-case
      *> id: turn-file-name-that-begins-with-ec
      *> rules: [SR-7.3.25.3-1, 2014-SR-7.3.20.2-1, 2002-SR-7.2.19.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn-file-name-that-begins-with-ec-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR1 (§2014:7.3.20.2 SR1, §2002:7.2.19.2 SR1):
      *> "Any user-defined word beginning with the COBOL characters
      *> 'EC-' is interpreted as an exception-name-1 rather than as
      *> file-name-1." EC-F1 is a file-name of the program, but the
      *> marked directive names it as an exception-name, and it is none
      *> of the exception names listed (SR2).
      *> Fails if a word that is no exception-name is taken for a
      *> file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNECF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EC-F1 ASSIGN TO "ecf1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD EC-F1.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-I-O EC-F1 CHECKING ON
           DISPLAY "DONE"
           STOP RUN.
