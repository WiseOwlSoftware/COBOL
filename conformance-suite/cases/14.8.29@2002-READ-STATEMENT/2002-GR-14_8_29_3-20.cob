      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-20
      *> rules: [2002-GR-14.8.29.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR20 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSWAP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDSWAP.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAAA" TO F-REC
           WRITE F-REC
           MOVE "BBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       DISPLAY F-REC " " WS-FS
               END-READ
           END-PERFORM
           DISPLAY "STATUS " WS-FS
           CLOSE F
           DISPLAY "COUNT " WS-CNT
           STOP RUN.
