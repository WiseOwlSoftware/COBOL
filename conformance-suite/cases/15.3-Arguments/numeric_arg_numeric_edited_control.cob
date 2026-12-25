*>--- conformance-case
*> id: numeric_arg_numeric_edited_control
*> rules: [AR-15.3-10, 2014-AR-15.3-9, 2002-AR-15.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1-numeric-arg-numeric-edited: the argument of ABS is a numeric data item with the same value.
IDENTIFICATION DIVISION.
PROGRAM-ID. POSPB1NUMARGEDITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC ZZ9.99.
01 N PIC 999V99 VALUE 12.34.
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R ROUNDED = FUNCTION ABS(N). *> <<
    MOVE R TO E.
    DISPLAY E.
    STOP RUN.
