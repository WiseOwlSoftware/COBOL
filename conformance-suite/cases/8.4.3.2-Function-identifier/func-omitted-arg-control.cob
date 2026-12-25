*>--- conformance-case
*> id: func-omitted-arg-control
*> rules: [SR-8.4.3.2.3-7, 2014-SR-8.4.2.2.2-7,
*>    2002-SR-8.4.2.2.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> func-omitted-arg:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFOMIT-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = FUNCTION SUM(2, 4).
    DISPLAY "OK".
    STOP RUN.
