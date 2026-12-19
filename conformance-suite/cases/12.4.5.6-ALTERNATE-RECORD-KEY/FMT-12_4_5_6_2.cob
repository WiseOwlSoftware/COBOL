      *>--- conformance-case
      *> id: FMT-12_4_5_6_2
      *> rules: [FMT-12.4.5.6.2]
      *> accept: {from: 2023}
      *> requires: [A.3-40]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.6.2 (ALTERNATE RECORD KEY clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.5.6.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALTKEY2.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDXF ASSIGN TO "ALTKEYG"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900         RECORD KEY IS K1
001000         ALTERNATE RECORD KEY IS AK SOURCE IS K2 K3
001100             WITH DUPLICATES.
001200 DATA DIVISION.
001300 FILE SECTION.
001400 FD  IDXF.
001500 01  IREC.
001600     05 K1 PIC X(3).
001700     05 K2 PIC X(1).
001800     05 K3 PIC X(1).
001900 WORKING-STORAGE SECTION.
002000 01  WS-EOF PIC X VALUE "N".
002100 PROCEDURE DIVISION.
002200 MAIN-PARA.
002300     OPEN OUTPUT IDXF
002400     MOVE "001" TO K1
002500     MOVE "B" TO K2
002600     MOVE "X" TO K3
002700     WRITE IREC
002800     MOVE "002" TO K1
002900     MOVE "A" TO K2
003000     MOVE "Y" TO K3
003100     WRITE IREC
003200     CLOSE IDXF
003300     OPEN INPUT IDXF
003400     PERFORM UNTIL WS-EOF = "Y"
003500         READ IDXF NEXT RECORD
003600             AT END MOVE "Y" TO WS-EOF
003700             NOT AT END DISPLAY K1 " " K2 K3
003800         END-READ
003900     END-PERFORM
004000     CLOSE IDXF
004100     STOP RUN.
