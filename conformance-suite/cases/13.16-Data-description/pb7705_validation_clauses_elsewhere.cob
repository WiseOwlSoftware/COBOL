*>--- conformance-case
*> id: pb7705_validation_clauses_elsewhere
*> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13, 2014-FMT-13.16.1]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7705. SR13 of the data description entry (§2014:13.16.2, §2023:13.16.3): "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC
      *> LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses shall not be specified in the same data
      *> description entry with the CONSTANT RECORD clause, or in any data description entry subordinate to" it. The clause begins
      *> in COBOL-2014.
      *> The same clauses of a record without CONSTANT RECORD, and a CONSTANT RECORD without them, are legal. The
      *> clauses act in a VALIDATE statement alone, so Y keeps its initial value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "1".
       01 D.
          05 Y PIC X VALUE "A" CLASS IS NUMERIC DESTINATION IS W DEFAULT "0".
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "C=" C " D=" D
           STOP RUN.
