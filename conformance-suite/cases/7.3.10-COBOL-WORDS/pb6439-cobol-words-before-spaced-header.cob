*>--- conformance-case
*> id: pb6439-cobol-words-before-spaced-header
*> rules: [SR-7.3.10.3-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.3 SR1 - a >>COBOL-WORDS directive before the first IDENTIFICATION DIVISION is
*> legal, the header words being separated by a run of spaces (kb/Work PB6439).
       >>COBOL-WORDS RESERVE "ZQX"
       IDENTIFICATION  DIVISION.
       PROGRAM-ID. PB6439B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB6439B".
           STOP RUN.
