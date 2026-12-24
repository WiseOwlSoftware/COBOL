*>--- conformance-case
*> id: pb516-based-in-file-section-ok
*> rules: [2002-SR-13.14.2-15, 2014-SR-13.16.2-16, SR-13.16.3-16]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb516-based-in-file-section:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB516FD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB516FD-C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       WORKING-STORAGE SECTION.
       77  Z PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
