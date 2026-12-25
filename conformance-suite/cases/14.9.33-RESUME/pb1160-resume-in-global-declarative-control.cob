*>--- conformance-case
*> id: pb1160-resume-in-global-declarative-control
*> rules: [SR-14.9.33.3-2, 2014-SR-14.9.31.2-2, 2002-SR-14.8.31.2-2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> The control of
*> pb1160-resume-in-global-declarative:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160DIR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "no-such-file-pb1160d.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       G1.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT F
           DISPLAY "OK"
           STOP RUN.
