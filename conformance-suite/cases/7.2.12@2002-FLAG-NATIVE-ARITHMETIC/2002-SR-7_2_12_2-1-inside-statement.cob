*>--- conformance-case
*> id: 2002-SR-7_2_12_2-1-inside-statement
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: 2002-SR-7_2_12_2-1-inside-statement-control
*> source-format: free
*>---
*> §2002:7.2.12.2 SR1 - "only between statements in the procedure division": the directive stands
*> inside the second DISPLAY statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6FNAPL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99
   VALUE 1.
PROCEDURE DIVISION.
    DISPLAY "OK"
    DISPLAY
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
       "OK"
    STOP RUN.
