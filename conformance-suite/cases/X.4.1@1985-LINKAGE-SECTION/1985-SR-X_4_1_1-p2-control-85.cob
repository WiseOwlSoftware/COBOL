      *>--- conformance-case
      *> id: 1985-SR-X_4_1_1-p2-control-85
      *> rules: [1985-SR-X.4.1.1-p2, 1985-SR-X.4.1.1-2,
      *>    1985-SR-VI.5.14.3-5, 1985-SR-VI.5.8.3-14]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.1.1 p2, of the noncontiguous items of the Linkage
      *> Section: "The following data clauses are required in each data
      *> description entry: 1. level-number 77 2. data-name 3. the
      *> PICTURE clause or the USAGE IS INDEX clause".
      *> Each item here has a data-name and one of the two clauses. The
      *> caller passes "A" and an index data item set to occurrence 3,
      *> so the called program shows A and the third element of its own
      *> table.
      *> The control of 1985-SR-X_4_1_1-2-nameless-85,
      *> 1985-SR-X_4_1_1-2-filler-85 and
      *> 1985-SR-X_4_1_1-p2-no-picture-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77LK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W-A PIC X VALUE "A".
       77  W-I USAGE IS INDEX.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SET W-I TO IX.
           CALL "P77LKS" USING W-A W-I.
           STOP RUN.
       END PROGRAM P77LK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77LKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       LINKAGE SECTION.
       77  ITEM-A PIC X.
       77  ITEM-B USAGE IS INDEX.
       77  ITEM-C PIC X.
       77  ITEM-D PIC X.
       PROCEDURE DIVISION USING ITEM-A ITEM-B.
       SUB-PARA.
           MOVE "PQRST" TO T.
           SET IX TO ITEM-B.
           DISPLAY ITEM-A E (IX).
           EXIT PROGRAM.
       END PROGRAM P77LKS.
