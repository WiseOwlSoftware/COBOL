*>--- conformance-case
*> id: pb505-table-value-dynamic-span-levels-ok
*> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> The control of pb505-table-value-dynamic-span-levels: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2ABBC7434.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS 2.
               10 T PIC X OCCURS DYNAMIC CAPACITY IN C1 VALUE "A" FROM (1 1) TO (1 3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1 1)
           STOP RUN.
