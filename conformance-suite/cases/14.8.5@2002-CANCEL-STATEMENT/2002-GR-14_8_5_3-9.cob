      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-9
      *> rules: [2002-GR-14.8.5.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR9 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MODE PIC 9.
       PROCEDURE DIVISION.
           MOVE 1 TO WS-MODE
           CALL "SUBPG" USING WS-MODE
           CANCEL "SUBPG"
           MOVE 2 TO WS-MODE
           CALL "SUBPG" USING WS-MODE
           STOP RUN.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "CANCTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD TFILE.
       01 TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       LINKAGE SECTION.
       01 LK-MODE PIC 9.
       PROCEDURE DIVISION USING LK-MODE.
           IF LK-MODE = 1
               OPEN OUTPUT TFILE
               MOVE "HELLO" TO TREC
               WRITE TREC
               DISPLAY "WRITE " WS-FS
           ELSE
               OPEN INPUT TFILE
               DISPLAY "OPEN " WS-FS
               READ TFILE
               DISPLAY "READ " WS-FS " " TREC
               CLOSE TFILE
           END-IF
           GOBACK.
       END PROGRAM SUBPG.
