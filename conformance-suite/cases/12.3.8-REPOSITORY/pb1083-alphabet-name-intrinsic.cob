*>--- conformance-case
*> id: pb1083-alphabet-name-intrinsic
*> rules: [2002-SR-12.2.7.2-12, 2014-SR-12.3.7.2-12, SR-12.3.8.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1083-alphabet-name-intrinsic-control
*> source-format: free
*>---
*> The alphabet-name PI is the name of an intrinsic function that the
*> REPOSITORY paragraph names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083SN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET PI IS NATIVE. *> <<
       REPOSITORY.
           FUNCTION PI E ABS INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "Q".
       PROCEDURE DIVISION.
           STOP RUN.
