      *>--- conformance-case
      *> id: pb78-object-computer-clause-without-name-85-control
      *> rules: [FMT-12.3.6.2, 1985-FMT-VI.4.4.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb78-object-computer-clause-without-name-85: a
      *> computer-name stands before the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB78N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
