*>--- conformance-case
*> id: g2014-flag-02-inside-a-statement
*> rules: [2014-SR-7.3.11.2-1]
*> flag: {kind: syntax, at: [2014]}
*> control: g2014-flag-02-inside-a-statement-control
*> source-format: free
*>---
*> §2014:7.3.11.2 SR1 - "may be specified only between clauses in divisions other than the procedure
*> division and only between statements in the procedure division": the directive stands inside the
*> second DISPLAY statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGDSTD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2) VALUE "OK".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY A
    DISPLAY
>>FLAG-02 ALL OFF *> <<
       "OK"
    STOP RUN.
