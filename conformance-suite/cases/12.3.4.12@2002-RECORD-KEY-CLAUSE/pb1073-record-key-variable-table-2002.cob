      *>--- conformance-case
      *> id: pb1073-record-key-variable-table-2002
      *> rules: [2002-SR-12.3.4.12.2-3, 1985-SR-IX.2.7.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: pb1073-record-key-variable-table-2002-control
      *> source-format: fixed
      *>---
      *> The prime record key is a group that holds an occurs-depending
      *> table, so it is a variable-length data item.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RKODO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IXF ASSIGN TO "RKODO.DAT"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
<<0900           RECORD KEY IS IG.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IXF.
001300 01  IXR.
001400     05  IK PIC X(3).
001500     05  IA PIC X(2).
001600     05  IG.
001700         10  IGN PIC 9.
001800         10  IGT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON IGN.
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT IXF.
002200     CLOSE IXF.
002300     DISPLAY "DONE".
002400     STOP RUN.
