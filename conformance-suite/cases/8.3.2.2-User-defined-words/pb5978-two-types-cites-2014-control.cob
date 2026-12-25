*>--- conformance-case
*> id: pb5978-two-types-cites-2014-control
*> rules: [SR-8.3.2.2-1, 2014-SR-8.3.1.1.1-p3]
*> accept: [2014]
*> source-format: free
*>---
*> The control of
*> pb5978-two-types-cites-2014:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978T4-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
           88 Z VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
