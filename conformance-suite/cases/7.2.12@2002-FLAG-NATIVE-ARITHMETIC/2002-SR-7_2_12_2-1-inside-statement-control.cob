*>--- conformance-case
*> id: 2002-SR-7_2_12_2-1-inside-statement-control
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of 2002-SR-7_2_12_2-1-inside-statement:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6FNAPLK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99
   VALUE 1.
PROCEDURE DIVISION.
    DISPLAY "OK"
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
    DISPLAY
       "OK"
    STOP RUN.
