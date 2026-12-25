      *>--- conformance-case
      *> id: GR-13_18_43_4-8
      *> rules: [GR-13.18.43.4-8, 2014-GR-13.18.43.3-8,
      *>    2014-GR-13.18.43.3-13, GR-13.18.43.4-13,
      *>    2002-GR-13.16.41.3-13, 2002-GR-13.16.41.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR8 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "RECSIZE.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RECSIZE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           RECORD IS VARYING IN SIZE FROM 4 TO 13 CHARACTERS.
       01  OUT-REC.
           05 O-CNT  PIC 9.
           05 O-HDR  PIC X(3).
           05 O-ALT  REDEFINES O-HDR PIC X(3).
           05 O-ITEM PIC X(3) OCCURS 0 TO 3 TIMES
                     DEPENDING ON O-CNT.
       FD  IN-FILE
           RECORD IS VARYING IN SIZE FROM 4 TO 13 CHARACTERS
           DEPENDING ON WS-LEN.
       01  IN-REC.
           05 I-CNT  PIC 9.
           05 I-HDR  PIC X(3).
           05 I-ITEM PIC X(3) OCCURS 0 TO 3 TIMES
                     DEPENDING ON I-CNT.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99 VALUE 0.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE 0 TO O-CNT
           MOVE "ABC" TO O-HDR
           WRITE OUT-REC
           MOVE 2 TO O-CNT
           MOVE "DEF" TO O-ALT
           MOVE "XXX" TO O-ITEM (1)
           MOVE "YYY" TO O-ITEM (2)
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E " " IN-REC (1:WS-LEN)
           READ IN-FILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E " " IN-REC (1:WS-LEN)
           CLOSE IN-FILE
           STOP RUN.
