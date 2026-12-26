      *>--- conformance-case
      *> id: GR-14_9_6_4-7
      *> rules: [GR-14.9.6.4-7, GR-14.9.6.1-p1, 2014-GR-14.9.6.3-7,
      *>    2002-GR-14.8.6.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.4 GR7 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "if any of the file connectors referenced by the other
      *> file-names" is open: FILE-B is, FILE-C, named before it, is
      *> not. A compiler that takes the area away unless all of them
      *> are open does not show AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSSRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "CLSSRAA"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "CLSSRAB"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-C ASSIGN TO "CLSSRAC"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FILE-A FILE-C FILE-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(5).
       FD  FILE-B.
       01  REC-B PIC X(5).
       FD  FILE-C.
       01  REC-C PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A
           OPEN OUTPUT FILE-B
           MOVE "FIRST" TO REC-A
           WRITE REC-A
           CLOSE FILE-A
           MOVE "AFTER" TO REC-A
           DISPLAY REC-B
           DISPLAY REC-A
           WRITE REC-B
           CLOSE FILE-B
           STOP RUN.
