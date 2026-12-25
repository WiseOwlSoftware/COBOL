      *>--- conformance-case
      *> id: GR-13_18_38_4-9
      *> rules: [GR-13.18.38.4-9, 2014-GR-13.18.38.3-9,
      *>    2002-GR-13.16.36.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR9 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "ODOVARF"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "ODOVARF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS.
       01  OUT-REC.
           05 CNT     PIC 99.
           05 ITM     PIC X OCCURS 1 TO 10 TIMES DEPENDING ON CNT.
       FD  IN-FILE
           RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS
               DEPENDING ON WS-LEN.
       01  IN-REC     PIC X(12).
       WORKING-STORAGE SECTION.
       01  WS-LEN     PIC 99.
       01  WS-EOF     PIC X VALUE "N".
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE 3 TO CNT
           MOVE "A" TO ITM (1)
           MOVE "B" TO ITM (2)
           MOVE "C" TO ITM (3)
           WRITE OUT-REC
           MOVE 5 TO CNT
           MOVE "V" TO ITM (1)
           MOVE "W" TO ITM (2)
           MOVE "X" TO ITM (3)
           MOVE "Y" TO ITM (4)
           MOVE "Z" TO ITM (5)
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE WS-LEN TO WS-LEN-E
                       DISPLAY WS-LEN-E " " IN-REC (1:WS-LEN)
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
