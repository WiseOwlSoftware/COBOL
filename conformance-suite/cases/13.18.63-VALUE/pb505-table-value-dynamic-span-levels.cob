*>--- conformance-case
*> id: pb505-table-value-dynamic-span-levels
*> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb505-table-value-dynamic-span-levels-ok
*> requires: [A.4.4]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR23: "If the TO phrase is specified and an
      *> OCCURS clause with a DYNAMIC phrase but no TO phrase is specified
      *> in the same entry or in any superordinate entry, the values of
      *> subscript-1 and subscript-2 corresponding to all levels higher
      *> than that of the OCCURS clause, if applicable, shall be equal"
      *> (§2014:13.18.63.2 SR20 says the same.)
      *> This leg: the level above the dynamic table has subscript-1 1 and
      *> subscript-2 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS 2.
               10 T PIC X OCCURS DYNAMIC CAPACITY IN C1 VALUE "A" FROM (1 1) TO (2 3). *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1 1)
           STOP RUN.
