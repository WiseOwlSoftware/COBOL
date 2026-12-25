      *>--- conformance-case
      *> id: GR-9_1_5-1
      *> rules: [GR-9.1.5-1, GR-13.4.5.1-p2, 2014-GR-9.1.2-p1,
      *>    2014-GR-8.3.1.1.1-L2.2, 2014-GR-9.1.5-1, GR-8.6.3-p3,
      *>    GR-8.3.2.2-L2.2, 2002-GR-8.3.1.1.1-L2.2, 2002-GR-9.1.5-1,
      *>    2002-GR-8.6.2-p3, 2014-GR-8.6.2-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.1.5 GR1 (Files). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTCONN.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT EXT-FILE
           MOVE "REC-MAIN" TO EXT-REC
           WRITE EXT-REC
           CALL "SUBPROG"
           CLOSE EXT-FILE
           OPEN INPUT EXT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ EXT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY EXT-REC
               END-READ
           END-PERFORM
           CLOSE EXT-FILE
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTCONN.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(8).
       PROCEDURE DIVISION.
           MOVE "REC-SUB1" TO EXT-REC
           WRITE EXT-REC
           GOBACK.
       END PROGRAM SUBPROG.
