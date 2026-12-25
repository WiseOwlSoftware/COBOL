*>--- conformance-case
*> id: picture_symbol_of_the_repertoire
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of 2014-SR-8_1_2-p1: the picture symbol is the letter X of the COBOL character repertoire.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICFWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X.
PROCEDURE DIVISION.
    DISPLAY "OK".
    STOP RUN.
