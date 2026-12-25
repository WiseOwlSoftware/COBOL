      *>--- conformance-case
      *> id: 1985-SR-VI_5_2_1-p2-no-picture-85
      *> rules: [1985-SR-VI.5.2.1-p2, 1985-SR-VI.5.3.3-3,
      *>    1985-SR-VI.5.9.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_5_2_1-p2-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.2.1 p2: "The following data clauses are required in
      *> each data description entry: 1. level-number 77 2. data-name 3.
      *> the PICTURE clause or the USAGE IS INDEX clause". The marked
      *> entry of level 77 has neither of the two clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  ITEM-A PIC X VALUE "A".
       77  ITEM-B USAGE IS INDEX.
       77  ITEM-C PIC X.
<<     77  ITEM-D.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQRST" TO T.
           SET IX TO 3.
           SET ITEM-B TO IX.
           SET IX TO 1.
           SET IX TO ITEM-B.
           DISPLAY ITEM-A E (IX).
           STOP RUN.
