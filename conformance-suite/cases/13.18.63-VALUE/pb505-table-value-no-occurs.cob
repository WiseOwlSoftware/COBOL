*>--- conformance-case
*> id: pb505-table-value-no-occurs
*> rules: [SR-13.18.63.3-18, 2002-SR-13.16.61.2-14,
*>    2014-SR-13.18.63.2-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb505-table-value-no-occurs-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR18: "A data description entry that contains the
      *> VALUE clause shall contain an OCCURS clause or be subordinate to a
      *> data description entry that contains an OCCURS clause."
      *> (§2002:13.16.61.2 SR14 and §2014:13.18.63.2 SR15 say the same, of
      *> the table format.)
      *> X is written in the table format (VALUE ... FROM) and no OCCURS
      *> clause applies to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "AB" FROM (1). *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X
           STOP RUN.
