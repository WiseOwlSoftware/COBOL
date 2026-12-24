      *>--- conformance-case
      *> id: 2002-SR-13_16_21_2-1
      *> rules: [2002-SR-13.16.21.2-1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.2 SR1: "Identifier-1 shall be described in the
      *> file, working-storage, local-storage, or linkage section as an
      *> unsigned integer data item." The legal side: the color is an
      *> unsigned integer item. The tests 2002-SR-13_16_21_2-1-2,
      *> 2002-SR-13_16_21_2-1-3 and 2002-SR-13_16_21_2-1-4 hold the
      *> refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-COL PIC 9 VALUE 4.
       01 FG-ED PIC Z.
       SCREEN SECTION.
       01 SCR.
           05 LINE 1 COLUMN 1 VALUE "HI"
              FOREGROUND-COLOR IS FG-COL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FG-COL TO FG-ED
           DISPLAY FG-ED
           MOVE 2 TO FG-COL
           ADD 1 TO FG-COL
           MOVE FG-COL TO FG-ED
           DISPLAY FG-ED
           STOP RUN.
