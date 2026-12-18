      *>--- conformance-case
      *> id: 2002-SR-13_16_49_2-5
      *> rules: [2002-SR-13.16.49.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.49.2 SR5 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 6 TO 8 CHARACTERS
           FORMAT CHARACTER DATA.
       01  R1 SELECT WHEN IS-A.
           05  TYPE-CODE   PIC X.
               88  IS-A    VALUE "A".
               88  IS-B    VALUE "B".
           05  R1-DATA     PIC X(5).
       01  R2 SELECT WHEN OTHER.
           05  R2-TYPE     PIC X.
           05  R2-NUM      PIC 9(7).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG        PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO TYPE-CODE
           MOVE "HELLO" TO R1-DATA
           WRITE R1
           MOVE "B" TO R2-TYPE
           MOVE 42 TO R2-NUM
           WRITE R2
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL EOF-FLAG = "Y"
               READ F1
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       IF IS-A
                           DISPLAY "A " R1-DATA
                       ELSE
                           DISPLAY "OTHER " R2-NUM
                       END-IF
               END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
