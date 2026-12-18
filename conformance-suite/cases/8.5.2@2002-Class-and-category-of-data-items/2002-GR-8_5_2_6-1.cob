      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-1
      *> rules: [2002-GR-8.5.2.6-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABCDE".
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  EXPL-IDX USAGE INDEX.
       01  GRP USAGE INDEX.
           05  IMPL-IDX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3
           SET EXPL-IDX TO IX
           SET IX TO 5
           SET IMPL-IDX TO IX
           SET IX TO 1
           DISPLAY ELT (IX)
           SET IX TO EXPL-IDX
           DISPLAY ELT (IX)
           SET IX TO IMPL-IDX
           DISPLAY ELT (IX)
           IF IX = IMPL-IDX
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
