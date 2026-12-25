*>--- conformance-case
*> id: constant-length-second-subscript-data-name-ok
*> rules: [SR-13.10.3-3, 2014-SR-13.10.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of constant-length-second-subscript-data-name: both subscripts are literals.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31CSK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 2.
01 T.
   05 G OCCURS 2.
      10 H PIC X(4) OCCURS 2.
01 K CONSTANT AS LENGTH OF H (1, 2).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
