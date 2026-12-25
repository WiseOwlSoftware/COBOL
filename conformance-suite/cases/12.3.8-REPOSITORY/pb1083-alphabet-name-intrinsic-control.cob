*>--- conformance-case
*> id: pb1083-alphabet-name-intrinsic-control
*> rules: [2002-SR-12.2.7.2-12, 2014-SR-12.3.7.2-12, SR-12.3.8.3-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1083-alphabet-name-intrinsic:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083SNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET PIE IS NATIVE.
       REPOSITORY.
           FUNCTION PI E ABS INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "Q".
       PROCEDURE DIVISION.
           STOP RUN.
