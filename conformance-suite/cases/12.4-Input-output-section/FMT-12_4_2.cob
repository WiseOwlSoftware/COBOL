      *>--- conformance-case
      *> id: FMT-12_4_2
      *> rules: [FMT-12.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.2 (Input-output section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IOSECT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT WORK-FILE ASSIGN TO "IOSECT.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-STATUS.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  WORK-FILE.
001200 01  WORK-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-STATUS PIC XX.
001500 PROCEDURE DIVISION.
001600     OPEN OUTPUT WORK-FILE
001700     MOVE "HELLO IO" TO WORK-REC
001800     WRITE WORK-REC
001900     CLOSE WORK-FILE
002000     OPEN INPUT WORK-FILE
002100     MOVE SPACES TO WORK-REC
002200     READ WORK-FILE
002300     DISPLAY "STATUS " WS-STATUS
002400     DISPLAY WORK-REC
002500     CLOSE WORK-FILE
002600     DISPLAY "DONE"
002700     STOP RUN.
