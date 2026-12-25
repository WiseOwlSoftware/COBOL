*>--- conformance-case
*> id: pb488-cond-var-after-constant-entry-ok
*> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-cond-var-after-constant-entry: the constant entry stands before A, and the level 88 entry
*> immediately follows the entry of A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-AFTER-CONST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 3.
       01 A PIC X(2) VALUE "AB".
       88 ORPHAN VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
