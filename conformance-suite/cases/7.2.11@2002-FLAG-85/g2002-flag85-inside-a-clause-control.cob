*>--- conformance-case
*> id: g2002-flag85-inside-a-clause-control
*> rules: [2002-SR-7.2.11.2-1, 2014-SR-7.3.12.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of g2002-flag85-inside-a-clause:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDCLBK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC
   X(2)
>>FLAG-85 ALL OFF *> <<
   VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
