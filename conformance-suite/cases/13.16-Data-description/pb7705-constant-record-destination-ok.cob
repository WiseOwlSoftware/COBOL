*>--- conformance-case
*> id: pb7705-constant-record-destination-ok
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of pb7705-constant-record-destination: the same DESTINATION
*> clause in a record without CONSTANT RECORD. The clause is in both
*> programs and both mark it, so a report of the clause alone (it is
*> obsolete from 2023, F.2) does not pass the test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 C.
          05 X PIC X VALUE "1" DESTINATION IS W.  *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
