*>--- conformance-case
*> id: g2014-flag-02-inside-a-clause-control
*> rules: [2014-SR-7.3.11.2-1]
*> accept: [2014]
*> source-format: free
*>---
*> The control of g2014-flag-02-inside-a-clause:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDCLDK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC
   X(2)
>>FLAG-02 ALL OFF *> <<
   VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
