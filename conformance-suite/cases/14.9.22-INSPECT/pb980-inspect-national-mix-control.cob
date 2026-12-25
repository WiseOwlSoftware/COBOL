*>--- conformance-case
*> id: pb980-inspect-national-mix-control
*> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4, SR-14.9.22.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb980-inspect-national-mix:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB980NEGI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XS  PIC X(4) VALUE "AB,C".
       PROCEDURE DIVISION.
           INSPECT XS REPLACING ALL "," BY ";"
           DISPLAY "XS=[" XS "]"
           STOP RUN.
