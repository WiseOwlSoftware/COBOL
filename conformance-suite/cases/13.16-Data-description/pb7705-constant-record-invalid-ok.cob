*>--- conformance-case
*> id: pb7705-constant-record-invalid-ok
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of pb7705-constant-record-invalid: the same INVALID clause in a record without CONSTANT RECORD. The
*> clause is in both programs and both mark it, so a report of the clause alone (it is obsolete from 2023, F.2) does
*> not pass the test. It acts in a VALIDATE statement alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705D-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C.
          05 X PIC X VALUE "1" INVALID WHEN X OF C = SPACE.  *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
