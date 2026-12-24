      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-26
      *> rules: [2002-GR-14.8.47.3-26, 2014-GR-14.9.47.3-27]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-18, 2014-A.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR26 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELEXT.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           PERFORM 3 TIMES
               MOVE "FIRST" TO RREC
               WRITE RREC
           END-PERFORM
           CLOSE RFILE
           OPEN EXTEND RFILE
           MOVE 0 TO WS-KEY
           MOVE "SECOND" TO RREC
           WRITE RREC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           MOVE "THIRD" TO RREC
           WRITE RREC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           CLOSE RFILE
           STOP RUN.
