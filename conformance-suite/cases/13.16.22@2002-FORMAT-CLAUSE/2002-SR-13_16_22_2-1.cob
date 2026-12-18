      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-1
      *> rules: [2002-SR-13.16.22.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.2 SR1 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 FORMAT CHARACTER DATA
           RECORD CONTAINS 6 TO 8 CHARACTERS.
       01  REC-ONE SELECT WHEN TYPE-A.
           05 R1-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 R1-DATA PIC X(5).
       01  REC-TWO SELECT WHEN OTHER.
           05 R2-TYPE PIC X.
           05 R2-NUM  PIC 9(7).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO R1-TYPE
           MOVE "HELLO" TO R1-DATA
           WRITE REC-ONE
           MOVE "B" TO R2-TYPE
           MOVE 42 TO R2-NUM
           WRITE REC-TWO
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF TYPE-A
                           DISPLAY "A:" R1-DATA
                       ELSE
                           DISPLAY "B:" R2-NUM
                       END-IF
               END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
