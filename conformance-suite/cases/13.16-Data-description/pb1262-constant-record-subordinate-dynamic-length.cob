*>--- conformance-case
*> id: pb1262-constant-record-subordinate-dynamic-length
*> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb1262-constant-record-subordinate-dynamic-length-ok
*> requires: [A.4.5]
*> source-format: free
*>---
      *> kb/Work PB1262 - SR13 names DYNAMIC LENGTH among the clauses barred from a subordinate entry (the subordinate screen listed five of the eight).
      *>   cite.py --check 13.16.3 "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "A" DYNAMIC LENGTH.  *> <<
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
