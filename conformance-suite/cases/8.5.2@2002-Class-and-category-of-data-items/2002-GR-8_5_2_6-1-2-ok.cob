      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-1-2-ok
      *> rules: [2002-GR-8.5.2.6-1, 2014-GR-8.5.2.7-1, GR-8.5.2.8-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_5_2_6-1-2: EXPL-IDX is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXNUMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 EXPL-IDX PIC 9(4) VALUE 3.
       01 N PIC 9(4) VALUE 0.
       01 NE PIC Z.
       PROCEDURE DIVISION.
           SET IX TO 3
           COMPUTE N = EXPL-IDX + 1
           MOVE N TO NE
           DISPLAY NE
           STOP RUN.
