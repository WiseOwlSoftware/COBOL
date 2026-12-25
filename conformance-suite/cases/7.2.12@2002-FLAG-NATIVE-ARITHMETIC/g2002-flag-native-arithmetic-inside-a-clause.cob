*>--- conformance-case
*> id: g2002-flag-native-arithmetic-inside-a-clause
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: g2002-flag-native-arithmetic-inside-a-clause-control
*> source-format: free
*>---
*> §2002:7.2.12.2 SR1 - "may be specified only between clauses in divisions other than the procedure
*> division and only between statements in the procedure division": the directive stands inside the
*> PICTURE clause of A.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDCLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
   X(2) VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
