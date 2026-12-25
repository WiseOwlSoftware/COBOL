      *>--- conformance-case
      *> id: user-word-repertoire-refusal-control
      *> rules: [SR-8.3.2.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The legal twin of a user-defined word holding a character
      *> outside the repertoire of ISO Annex B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4B1OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AZC PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
