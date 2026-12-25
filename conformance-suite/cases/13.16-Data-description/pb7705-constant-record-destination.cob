*>--- conformance-case
*> id: pb7705-constant-record-destination
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb7705-constant-record-destination-ok
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.16.3 SR13 (§2014:13.16.2 SR13): "The ANY LENGTH, BASED, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and
*> validation-clauses shall not be specified in the same data description
*> entry with the CONSTANT RECORD clause, or in any data description entry
*> subordinate to a data description entry with the CONSTANT RECORD clause."
*> X has the validation clause DESTINATION and is subordinate to C. A compiler
*> that knows only the CLASS clause of the validation-clauses accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "1" DESTINATION IS W.  *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
