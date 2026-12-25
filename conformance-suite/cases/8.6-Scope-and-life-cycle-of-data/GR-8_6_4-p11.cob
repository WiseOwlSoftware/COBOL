      *>--- conformance-case
      *> id: GR-8_6_4-p11
      *> rules: [GR-8.6.4-p11,
      *>    2002-GR-8.6.3-p11, 2014-GR-8.6.3-p11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.4: "A table index is treated as a static item if the
      *> associated table is static and as an automatic item if the
      *> associated table is automatic." REC-F2 calls itself with 3, 2
      *> and 1 and sets both indexes to its argument before the call.
      *> After the call the index LX of the table in local-storage has
      *> the value of its own activation, 1, 2 and 3 from the innermost
      *> out; the index WX of the table in working-storage has the last
      *> value set by any activation, 1.
      *> Fails if the index of the automatic table is shared, or the
      *> index of the static table is per activation.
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
       01 E-1 PIC X.
       01 E-2 PIC X.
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
           MOVE LS-V TO E-1
           MOVE OUT-N TO E-2
           DISPLAY "LV=" E-1 " LX=" E-2
           SET OUT-N TO WX
           MOVE OUT-N TO E-2
           DISPLAY "WX=" E-2
           GOBACK.
       END PROGRAM REC-F2.
