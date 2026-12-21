      *>--- conformance-case
      *> id: GR-13_7_4-2
      *> rules: [GR-13.7.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.4 GR2 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL
           SET IX TO 3
           CALL "SUBP" USING TBL
           DISPLAY ELEM (IX)
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LTBL.
          05 LELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION USING LTBL.
           SET IX TO 1
           DISPLAY LELEM (IX)
           SET IX UP BY 3
           DISPLAY LELEM (IX)
           GOBACK.
       END PROGRAM SUBP.
