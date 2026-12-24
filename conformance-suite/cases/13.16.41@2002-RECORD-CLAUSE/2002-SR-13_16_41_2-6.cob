      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-6
      *> rules: [SR-13.18.43.3-7, 2002-SR-13.16.41.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-43]
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.2 SR6 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR6:
      *> "Integer-2 shall be greater than or equal to zero." GR15: after
      *> a successful READ, data-name-1 holds the record's bytes (5),
      *> but the test DISPLAYs unedited numeric WS-LEN; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.43.3 SR7: zero is allowed as integer-2. Fails if it
      *> is refused.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RECZERO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT VFILE ASSIGN TO "RECZERO.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-FS.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  VFILE
001200     RECORD IS VARYING IN SIZE FROM 0 TO 80 CHARACTERS
001300         DEPENDING ON WS-LEN.
001400 01  VREC.
001500     05 VREC-DATA PIC X(80).
001600 WORKING-STORAGE SECTION.
001700 01  WS-LEN   PIC 99 VALUE 0.
001800 01  WS-LEN-E PIC Z9.
001900 01  WS-FS    PIC XX VALUE SPACES.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT VFILE
002300     MOVE SPACES TO VREC
002400     MOVE "HELLO" TO VREC-DATA
002500     MOVE 5 TO WS-LEN
002600     WRITE VREC
002700     CLOSE VFILE
002800     MOVE 0 TO WS-LEN
002900     OPEN INPUT VFILE
003000     READ VFILE
003100         AT END DISPLAY "EOF"
003200     END-READ
003300     MOVE WS-LEN TO WS-LEN-E
003400     DISPLAY "LEN=" WS-LEN-E
003500     DISPLAY VREC-DATA(1:5)
003600     CLOSE VFILE
003700     STOP RUN.
