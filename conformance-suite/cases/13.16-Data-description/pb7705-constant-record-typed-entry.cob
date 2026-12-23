*>--- conformance-case
*> id: pb7705-constant-record-typed-entry
*> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7705. SR13 of the data description entry (§2014:13.16.2, §2023:13.16.3): "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC
      *> LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses shall not be specified in the same data
      *> description entry with the CONSTANT RECORD clause, or in any data description entry subordinate to" it. The clause begins
      *> in COBOL-2014.
      *> The clause is written in the type declaration, whose description the TYPE clause gives the subordinate entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7705F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X VALUE "1" DEFAULT "Z".
       01 C CONSTANT RECORD.
          05 X TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
