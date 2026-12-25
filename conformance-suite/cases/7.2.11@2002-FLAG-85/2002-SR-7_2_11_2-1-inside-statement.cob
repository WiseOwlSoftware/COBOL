*>--- conformance-case
*> id: 2002-SR-7_2_11_2-1-inside-statement
*> rules: [2002-SR-7.2.11.2-1, 2014-SR-7.3.12.2-1]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: 2002-SR-7_2_11_2-1-inside-statement-control
*> source-format: free
*>---
*> §2002:7.2.11.2 SR1 - "only between statements in the procedure division": the directive stands
*> inside the second DISPLAY statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F85PL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99
   VALUE 1.
PROCEDURE DIVISION.
    DISPLAY "OK"
    DISPLAY
>>FLAG-85 ALL OFF *> <<
       "OK"
    STOP RUN.
