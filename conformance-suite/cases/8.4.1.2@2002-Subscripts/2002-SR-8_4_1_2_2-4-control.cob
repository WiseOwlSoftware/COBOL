      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-4-control
      *> rules: [2002-SR-8.4.1.2.2-4, 2014-SR-8.4.1.2.2-4,
      *>    SR-8.4.2.3.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_1_2_2-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB-A.
          05 ELEM-A PIC X OCCURS 3 TIMES INDEXED BY IX-A.
       01 TAB-B.
          05 ELEM-B PIC X OCCURS 3 TIMES INDEXED BY IX-B.
       PROCEDURE DIVISION.
           SET IX-A TO 1
           SET IX-B TO 1
           MOVE "X" TO ELEM-A (IX-A)
           DISPLAY ELEM-A (IX-A)
           STOP RUN.
