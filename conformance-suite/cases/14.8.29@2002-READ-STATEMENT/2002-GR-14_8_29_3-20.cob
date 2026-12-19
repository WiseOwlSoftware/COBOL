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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR20: 'If ... the end of reel/unit is recognized
      *> ... a reel/unit swap occurs and the current volume pointer is
      *> updated to point to the next reel/unit'; what the text leaves
      *> to the implementor, which this test does not show: Whether a
      *> physical file spans more than one reel/unit, and when an end of
      *> reel/unit is met, are set by the device and operating
      *> environment; no 2002 syntax makes a file multi-volume. A
      *> one-unit file never swaps, so the rule's effect cannot be
      *> shown; by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 WS-FS PIC XX VALUE SPACES.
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
           IF WS-CNT = 2
               DISPLAY "COUNT 2"
           ELSE
               DISPLAY "COUNT WRONG"
           END-IF
           STOP RUN.
