      *>--- conformance-case
      *> id: index-name-of-another-table-85
      *> rules: [1985-SR-IV.4.3.8.2.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: index-name-of-another-table-85-control
      *>---
      *> §1985:IV.4.3.8.2.3 SR3: "Index-name-1 must correspond to a data
      *> description entry in the hierarchy of the table being
      *> referenced which contains an INDEXED BY phrase specifying that
      *> index-name." IX-B belongs to TAB-B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOTH85.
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
<<         MOVE "X" TO ELEM-A (IX-B).
           DISPLAY "OK".
           STOP RUN.
