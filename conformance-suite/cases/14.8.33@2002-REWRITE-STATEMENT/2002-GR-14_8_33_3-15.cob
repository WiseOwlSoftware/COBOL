      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-15
      *> rules: [2002-GR-14.8.33.3-15, 2014-GR-14.9.33.3-15]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR15 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: when the bytes to be written exceed the
      *> bytes in record-name-1, the bytes beyond its end are undefined;
      *> GR16 can also make this REWRITE fail with '44'; what the text
      *> leaves to the implementor, which this test does not show: GR15
      *> leaves REC-LONG(6:5) undefined. GR16 sets '44' when
      *> record-name-1's bytes differ from the replaced record's, so
      *> whether this REWRITE succeeds (ABCDE vs 01234) is open. DISPLAY
      *> WS-LEN is unedited numeric (undefined: §2002:B.2 item 48); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A relative file, sizes in bytes: a sequential REWRITE of a
      *> 5-byte record over a 10-byte one gets '44' (§2002:14.8.33.3
      *> GR16), after which continuing is the implementor's
      *> (§2002:9.1.12 p3); relative record sizes may differ (GR17). A RECORD clause
      *> counts bytes (§2002:13.16.41.3 GR3) and the bytes per character
      *> are the implementor's (§2002:B.1 item 173), so no size is
      *> written as an integer: the bounds come from the records (GR9,
      *> GR10) and the lengths from BYTE-LENGTH. Bytes beyond REC-SHORT
      *> are undefined (§2002:14.8.33.3 GR15) and are not shown.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWGR15.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F ASSIGN TO "RWFILE"
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS RANDOM
000900         RELATIVE KEY IS WS-KEY
001000         FILE STATUS IS FS.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  F
001400     RECORD IS VARYING IN SIZE
001500         DEPENDING ON WS-LEN.
001600 01  REC-LONG  PIC X(10).
001700 01  REC-SHORT PIC X(5).
001800 WORKING-STORAGE SECTION.
001900 01  WS-LEN    PIC 99 VALUE 0.
002000 01  WS-FULL   PIC 99 VALUE 0.
002100 01  WS-CH     PIC 99 VALUE 0.
002200 01  WS-KEY    PIC 9(4) VALUE 1.
002300 01  FS        PIC XX VALUE SPACES.
002400 01  WS-LEN-ED PIC Z9.
002500 PROCEDURE DIVISION.
002600 MAIN-PARA.
002700     MOVE FUNCTION BYTE-LENGTH (REC-LONG) TO WS-FULL
002800     OPEN OUTPUT F
002900     MOVE 1 TO WS-KEY
003000     MOVE WS-FULL TO WS-LEN
003100     MOVE "0123456789" TO REC-LONG
003200     WRITE REC-LONG
003300     CLOSE F
003400     OPEN I-O F
003500     MOVE 1 TO WS-KEY
003600     READ F
003700     MOVE "ABCDE" TO REC-SHORT
003800     MOVE WS-FULL TO WS-LEN
003900     REWRITE REC-SHORT
004000     DISPLAY "REWRITE " FS
004100     MOVE 0 TO WS-LEN
004200     READ F
004300     DISPLAY "READ " FS
004400     COMPUTE WS-CH =
004450         WS-LEN / FUNCTION BYTE-LENGTH (REC-LONG (1:1))
004500     MOVE WS-CH TO WS-LEN-ED
004600     DISPLAY "LEN " WS-LEN-ED
004700     DISPLAY "DATA " REC-LONG(1:5)
004800     CLOSE F
004900     STOP RUN.
