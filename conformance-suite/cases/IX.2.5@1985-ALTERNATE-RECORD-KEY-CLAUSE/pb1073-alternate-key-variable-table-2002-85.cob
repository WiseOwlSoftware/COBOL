      *>--- conformance-case
      *> id: pb1073-alternate-key-variable-table-2002-85
      *> rules: [1985-SR-IX.2.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb1073-alternate-key-variable-table-2002-85-control
      *> source-format: fixed
      *>---
      *> The alternate record key is a group that holds an occurs-depending
      *> table, so it is a variable-length data item.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. AKODO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IXF ASSIGN TO "AKODO.DAT"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900           RECORD KEY IS IK
<<1000           ALTERNATE RECORD KEY IS IG.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IXF.
001400 01  IXR.
001500     05  IK PIC X(3).
001600     05  IA PIC X(2).
001700     05  IG.
001800         10  IGN PIC 9.
001900         10  IGT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON IGN.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IXF.
002300     CLOSE IXF.
002400     DISPLAY "DONE".
002500     STOP RUN.
