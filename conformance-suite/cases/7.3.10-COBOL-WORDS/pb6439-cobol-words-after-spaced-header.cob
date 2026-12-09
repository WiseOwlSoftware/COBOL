*>--- conformance-case
*> id: pb6439-cobol-words-after-spaced-header
*> rules: [SR-7.3.10.3-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.10.3 SR1 - a >>COBOL-WORDS directive may be specified only before the first
*> IDENTIFICATION DIVISION. The header words are separated by a RUN of separator spaces (two here),
*> so the header is the unit start and the directive below it is out of place (COBOL2652, kb/Work PB6439).
       IDENTIFICATION  DIVISION.
       >>COBOL-WORDS UNDEFINE "ZQX"
       PROGRAM-ID. PB6439A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB6439A".
           STOP RUN.
