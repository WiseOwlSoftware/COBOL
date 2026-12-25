*>--- conformance-case
*> id: pb505-table-value-subordinate-dynamic-no-to-ok
*> rules: [SR-13.18.63.3-22, 2014-SR-13.18.63.2-19]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> The control of pb505-table-value-subordinate-dynamic-no-to: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C209036C8A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS DYNAMIC CAPACITY IN C1.
               10 X PIC X(2) VALUE "AB" FROM (1) TO (2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X(1)
           STOP RUN.
