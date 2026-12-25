*>--- conformance-case
*> id: redefines_record_that_is_not_constant
*> rules: [SR-13.18.44.3-13, 2014-SR-13.18.44.2-13]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:13.18.44.3 SR13: "The data description entry for
*> data-name-2 shall not contain the CONSTANT RECORD clause."
*> The control of pb1280-redefines-constant-record: the same
*> program with the violation removed (the redefined record has
*> no CONSTANT RECORD clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C061.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 X PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
