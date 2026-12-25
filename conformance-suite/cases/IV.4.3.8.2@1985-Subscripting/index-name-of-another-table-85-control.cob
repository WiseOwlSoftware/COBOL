      *>--- conformance-case
      *> id: index-name-of-another-table-85-control
      *> rules: [1985-SR-IV.4.3.8.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of index-name-of-another-table-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOTH85-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB-A.
          05 ELEM-A PIC X OCCURS 3 TIMES INDEXED BY IX-A.
       01 TAB-B.
          05 ELEM-B PIC X OCCURS 3 TIMES INDEXED BY IX-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX-A TO 1.
           SET IX-B TO 1.
           MOVE "X" TO ELEM-A (IX-A).
           DISPLAY "OK".
           STOP RUN.
