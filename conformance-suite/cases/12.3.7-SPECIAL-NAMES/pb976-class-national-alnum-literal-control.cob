*>--- conformance-case
*> id: pb976-class-national-alnum-literal-control
*> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17, 2002-SR-12.2.6.2-17]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb976-class-national-alnum-literal: the same
*> program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB976NEGK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS HN FOR NATIONAL IS N"0" THRU N"9".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NX PIC N(2) VALUE N"12".
PROCEDURE DIVISION.
    IF NX IS HN DISPLAY "IN" END-IF
    STOP RUN.
