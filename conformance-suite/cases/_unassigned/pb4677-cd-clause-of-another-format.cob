      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4677-cd-clause-of-another-format
      *> rules: []
      *> portable: unverified
      *>---
      *> kb/Work PB4677 - ISO/IEC 1989:2002 A.1.2.1: ERROR KEY is printed in Format 2 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4677R4.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD C1 FOR INPUT ERROR KEY IS E1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
