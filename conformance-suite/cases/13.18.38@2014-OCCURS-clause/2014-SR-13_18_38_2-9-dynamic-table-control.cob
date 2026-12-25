      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-9-dynamic-table-control
      *> rules: [2014-SR-13.18.38.2-9, SR-13.18.38.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR9: the control of
      *> 2014-SR-13_18_38_2-9-dynamic-table, the same program with the
      *> dynamic-capacity table beside the key G and not in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33K9C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY G INDEXED BY IX.
             10 G.
                15 F PIC X.
             10 E OCCURS DYNAMIC CAPACITY IN C.
                15 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
