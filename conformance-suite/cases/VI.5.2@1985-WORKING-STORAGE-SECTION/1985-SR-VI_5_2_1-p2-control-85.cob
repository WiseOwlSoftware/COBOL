      *>--- conformance-case
      *> id: 1985-SR-VI_5_2_1-p2-control-85
      *> rules: [1985-SR-VI.5.2.1-p2, 1985-SR-VI.5.2.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.2.1 p2, of the noncontiguous items of the
      *> Working-Storage Section: "The following data clauses are
      *> required in each data description entry: 1. level-number 77 2.
      *> data-name 3. the PICTURE clause or the USAGE IS INDEX clause".
      *> Each item here has a data-name and one of the two clauses.
      *> ITEM-B is set to 3 through an index-name, so the element it
      *> selects is the third.
      *> The control of 1985-SR-VI_5_2_1-2-nameless-85,
      *> 1985-SR-VI_5_2_1-2-filler-85 and
      *> 1985-SR-VI_5_2_1-p2-no-picture-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  ITEM-A PIC X VALUE "A".
       77  ITEM-B USAGE IS INDEX.
       77  ITEM-C PIC X.
       77  ITEM-D PIC X.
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
