      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-7
      *> rules: [2002-GR-13.16.41.3-7, 2002-GR-13.16.41.3-2, 2014-GR-13.18.43.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.3 GR7 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item.
      *> WS-LEN PIC 99 is DISPLAYed directly. GR15: after READ,
      *> data-name-1 holds the record's byte count; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "HELLO" TO VREC
           MOVE 5 TO WS-LEN
           WRITE VREC
           DISPLAY WS-FS
           MOVE "ABCDEFGHIJKLMNOPQRST" TO VREC
           MOVE 20 TO WS-LEN
           WRITE VREC
           DISPLAY WS-FS
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E " " VREC(1:WS-LEN)
           READ VFILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E " " VREC(1:WS-LEN)
           CLOSE VFILE
           STOP RUN.
