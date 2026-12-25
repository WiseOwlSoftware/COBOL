*>--- conformance-case
*> id: g2002-flag85-inside-statement-control
*> rules: [2002-SR-7.2.11.2-1, 2014-SR-7.3.12.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of g2002-flag85-inside-statement: the directive stands between two statements.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLAG85INK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99 VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
>>FLAG-85 ALL OFF
    DISPLAY
       "OK"
    STOP RUN.
