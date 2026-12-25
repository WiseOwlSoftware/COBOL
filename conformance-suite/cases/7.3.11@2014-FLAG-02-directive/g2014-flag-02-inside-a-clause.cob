*>--- conformance-case
*> id: g2014-flag-02-inside-a-clause
*> rules: [2014-SR-7.3.11.2-1]
*> flag: {kind: syntax, at: [2014]}
*> control: g2014-flag-02-inside-a-clause-control
*> source-format: free
*>---
*> §2014:7.3.11.2 SR1 - "may be specified only between clauses in divisions other than the procedure
*> division and only between statements in the procedure division": the directive stands inside the
*> PICTURE clause of A.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDCLD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC
>>FLAG-02 ALL OFF *> <<
   X(2) VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
