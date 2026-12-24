*>--- conformance-case
*> id: pb505-table-value-subordinate-dynamic-no-to
*> rules: [SR-13.18.63.3-22, 2014-SR-13.18.63.2-19]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb505-table-value-subordinate-dynamic-no-to-ok
*> requires: [A.4.4]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR22: "A VALUE clause without the TO phrase shall
      *> not be specified in the same entry as an OCCURS clause with a
      *> DYNAMIC phrase but no TO phrase, or in any entry subordinate to
      *> such an OCCURS clause." (§2014:13.18.63.2 SR19 says the same.)
      *> This leg: the VALUE clause is subordinate to a dynamic table that
      *> has no TO phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS DYNAMIC CAPACITY IN C1.
               10 X PIC X(2) VALUE "AB" FROM (1). *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X(1)
           STOP RUN.
