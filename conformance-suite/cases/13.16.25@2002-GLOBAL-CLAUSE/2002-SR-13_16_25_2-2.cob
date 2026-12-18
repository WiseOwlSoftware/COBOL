      *>--- conformance-case
      *> id: 2002-SR-13_16_25_2-2
      *> rules: [2002-SR-13.16.25.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.2 SR2 (GLOBAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAGLOB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SRAFILEA"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "SRAFILEB"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-C ASSIGN TO "SRAFILEC"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FILE-A FILE-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(10).
       FD  FILE-B.
       01  REC-B PIC X(10).
       FD  FILE-C IS GLOBAL.
       01  REC-C PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A FILE-B FILE-C
           MOVE "SHAREDAREA" TO REC-A
           DISPLAY REC-B
           MOVE "GLOBALFILE" TO REC-C
           CALL "SHOWC"
           CLOSE FILE-A FILE-B FILE-C
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHOWC.
       PROCEDURE DIVISION.
       SHOW-PARA.
           DISPLAY REC-C
           EXIT PROGRAM.
       END PROGRAM SHOWC.
       END PROGRAM SRAGLOB.
