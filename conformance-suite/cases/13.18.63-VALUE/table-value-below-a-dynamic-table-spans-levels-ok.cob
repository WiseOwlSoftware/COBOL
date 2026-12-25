      *>--- conformance-case
      *> id: table-value-below-a-dynamic-table-spans-levels-ok
      *> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of
      *> table-value-below-a-dynamic-table-spans-levels: the same
      *> program without the violation. Both subscripts of G are 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNSPANC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
          05 G OCCURS 2.
             10 T OCCURS DYNAMIC CAPACITY IN C1.
<<              15 X PIC X VALUE "A" FROM (1 1) TO (1 3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X (1 1)
           STOP RUN.
