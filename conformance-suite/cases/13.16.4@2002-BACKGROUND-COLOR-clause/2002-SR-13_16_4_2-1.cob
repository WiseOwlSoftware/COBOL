      *>--- conformance-case
      *> id: 2002-SR-13_16_4_2-1
      *> rules: [2002-SR-13.16.4.2-1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.4.2 SR1: "Identifier-1 shall be described in the
      *> file, working-storage, local-storage, or linkage section as an
      *> unsigned integer data item." The legal side: the color is an
      *> unsigned integer item. The tests 2002-SR-13_16_4_2-1-2,
      *> 2002-SR-13_16_4_2-1-3 and 2002-SR-13_16_4_2-1-4 hold the
      *> refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG-COLOR       PIC 9 VALUE 4.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "HELLO"
               BACKGROUND-COLOR IS BG-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO BG-COLOR
           ADD 3 TO BG-COLOR
           IF BG-COLOR = 5
               DISPLAY "BG OK"
           ELSE
               DISPLAY "BG BAD"
           END-IF
           STOP RUN.
