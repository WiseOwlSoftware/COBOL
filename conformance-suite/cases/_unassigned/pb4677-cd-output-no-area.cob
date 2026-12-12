      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4677-cd-output-no-area
      *> rules: []
      *> portable: unverified
      *>---
      *> kb/Work PB4677 - ISO/IEC 1989:2002 A.1.2.2 SR8, the output twin of SR4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4677R7.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD C1 FOR OUTPUT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
