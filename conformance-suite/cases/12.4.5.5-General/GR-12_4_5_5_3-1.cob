      *>--- conformance-case
      *> id: GR-12_4_5_5_3-1
      *> rules: [GR-12.4.5.5.3-1, GR-12.1-p1, GR-12.4.1-p1,
      *>    GR-12.4.4.1-p1, GR-12.4.5-p1, 2014-GR-12.4.4.4.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.5.3 GR1 (General). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "ACCDEF.DAT"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4) VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
           OPEN OUTPUT RFILE
           MOVE "ALPHA" TO RREC
           WRITE RREC
           MOVE "BRAVO" TO RREC
           WRITE RREC
           MOVE "DELTA" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ RFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-E
                       DISPLAY RREC " " WS-KEY-E
               END-READ
           END-PERFORM
           CLOSE RFILE
           STOP RUN.
