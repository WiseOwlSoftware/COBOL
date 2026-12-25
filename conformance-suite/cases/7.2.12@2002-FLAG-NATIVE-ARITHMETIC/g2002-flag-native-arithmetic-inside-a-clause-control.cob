*>--- conformance-case
*> id: g2002-flag-native-arithmetic-inside-a-clause-control
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of g2002-flag-native-arithmetic-inside-a-clause:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDCLCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC
   X(2)
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
   VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
