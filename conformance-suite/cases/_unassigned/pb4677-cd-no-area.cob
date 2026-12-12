      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4677-cd-no-area
      *> rules: []
      *> portable: unverified
      *>---
      *> kb/Work PB4677 - ISO/IEC 1989:2002 A.1.2.2 SR4: with neither option, a level 01
      *> entry shall follow the CD entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4677R6.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD C1 FOR INPUT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
