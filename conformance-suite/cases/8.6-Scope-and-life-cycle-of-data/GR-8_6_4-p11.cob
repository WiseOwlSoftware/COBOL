      *>--- conformance-case
      *> id: GR-8_6_4-p11
      *> rules: [GR-8.6.4-p11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.4 (GR-8.6.4-p11): "A table index is treated as a
      *> static item if the associated table is static and as an ..."
      *> An index of an automatic table is per activation and one of
      *> a static table is shared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-F5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           CALL "REC-F2" USING DEPTH
           STOP RUN.
       END PROGRAM MAINP-F5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REC-F2 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TBL.
          05 WE PIC X OCCURS 5 TIMES INDEXED BY WX.
       01 NEXT-D PIC 9.
       01 OUT-N PIC 9.
       LOCAL-STORAGE SECTION.
       01 LS-V PIC 9.
       01 LS-TBL.
          05 LE PIC X OCCURS 5 TIMES INDEXED BY LX.
       LINKAGE SECTION.
       01 D PIC 9.
       PROCEDURE DIVISION USING D.
           MOVE D TO LS-V
           SET LX TO D
           SET WX TO D
           IF D > 1
               SUBTRACT 1 FROM D GIVING NEXT-D
               CALL "REC-F2" USING NEXT-D
           END-IF
           SET OUT-N TO LX
           DISPLAY "LV=" LS-V " LX=" OUT-N
           SET OUT-N TO WX
           DISPLAY "WX=" OUT-N
           GOBACK.
       END PROGRAM REC-F2.
