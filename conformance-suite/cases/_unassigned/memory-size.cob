*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: memory-size
*> rules: []
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGMS01.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. GENERIC-BOX
    MEMORY SIZE 64000 WORDS.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
