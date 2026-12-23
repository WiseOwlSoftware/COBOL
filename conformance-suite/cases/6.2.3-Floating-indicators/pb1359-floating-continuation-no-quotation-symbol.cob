*>--- conformance-case
*> id: pb1359-floating-continuation-no-quotation-symbol
*> rules: [SR-6.2.3.2-6, SR-6.4.2-p2, 2014-GR-6.3.4-p5,
*>    2014-SR-6.2.2.1-6, 2014-SR-6.4.1-p2]
*> source-format: free
*> portable: unverified
*>---
*> 6.4.2: 'The first nonblank character on the continuation line shall be a
*> quotation symbol matching the quotation symbol used in the opening
*> delimiter' - free form (kb/Work PB1359, PB1492).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1359FNQ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(12) VALUE "AB"-
   CD".
PROCEDURE DIVISION.
DISPLAY X.
    STOP RUN.
