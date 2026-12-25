*>--- conformance-case
*> id: g2002-flag85-inside-statement
*> rules: [2002-SR-7.2.11.2-1]
*> flag: {kind: syntax, at: [2002]}
*> control: g2002-flag85-inside-statement-control
*> source-format: free
*>---
*> A FLAG-85 directive stands inside the DISPLAY statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLAG85IN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99 VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    DISPLAY
>>FLAG-85 ALL OFF *> <<
       "OK"
    STOP RUN.
