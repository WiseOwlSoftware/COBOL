      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-6
      *> rules: [2002-SR-14.8.36.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR6 (SORT statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRTKEY.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SD1 ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SD1.
001000 01  SD-REC.
001100     05 SD-K PIC X(3).
001200 WORKING-STORAGE SECTION.
001300 01  WS-K PIC X(3).
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     SORT SD1 ON ASCENDING KEY WS-K
001700         INPUT PROCEDURE IN-P
001800         OUTPUT PROCEDURE OUT-P.
001900     STOP RUN.
002000 IN-P.
002100     MOVE "BBB" TO SD-K
002200     RELEASE SD-REC
002300     MOVE "AAA" TO SD-K
002400     RELEASE SD-REC.
002500 OUT-P.
002600     RETURN SD1 AT END DISPLAY "END"
002700         NOT AT END DISPLAY SD-K
002800     END-RETURN.
