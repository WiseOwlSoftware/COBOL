      *>--- conformance-case
      *> id: 2002-GR-13_6_3-2
      *> rules: [2002-GR-13.6.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.6.3 GR2 (Linkage section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL
           SET IX TO 3
           CALL "SUBPGM" USING TBL
           DISPLAY ELEM (IX)
           DISPLAY TBL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LTBL.
          05 LELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION USING LTBL.
           SET IX TO 1
           DISPLAY LELEM (IX)
           MOVE "Z" TO LELEM (IX)
           SET IX TO 5
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
