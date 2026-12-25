*>--- conformance-case
*> id: g2002-prototype-special-names-class-control
*> rules: [SR-10.6.2-4, 2014-SR-10.6.2-4, 2002-SR-10.5.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-prototype-special-names-class:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANBK IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRANBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANMBK.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRANMBK.
