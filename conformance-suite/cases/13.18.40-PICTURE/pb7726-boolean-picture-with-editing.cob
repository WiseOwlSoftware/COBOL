      *>--- conformance-case
      *> id: pb7726-boolean-picture-with-editing
      *> rules: [GR-13.18.40.4-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A boolean item is described with the symbol 1 alone
      *> (§2002:13.16.38.3 GR8, §2014:13.18.40.3 GR8, §2023:13.18.40.4
      *> GR8). The EDITING phrase is COBOL-2023; below it the phrase is
      *> refused too. (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 11T EDITING T IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
