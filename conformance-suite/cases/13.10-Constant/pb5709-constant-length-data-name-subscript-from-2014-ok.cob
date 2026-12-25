*>--- conformance-case
*> id: pb5709-constant-length-data-name-subscript-from-2014-ok
*> rules: [2014-SR-13.10.2-3, SR-13.10.3-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb5709-constant-length-data-name-subscript-from-2014:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709NO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS LENGTH OF E (2).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
