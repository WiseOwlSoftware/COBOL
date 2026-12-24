      *>--- conformance-case
      *> id: SR-13_18_51_3-5
      *> rules: [SR-13.18.51.3-5, 2014-SR-13.18.51.2-5, DOC-A.4.8-2]
      *> accept: {from: 2014}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR5 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.51.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS
           FORMAT CHARACTER DATA.
       01  REC-A SELECT WHEN TYPE-A.
           05 REC-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 A-DATA   PIC X(5).
       01  REC-B SELECT WHEN OTHER.
           05 B-TYPE   PIC X.
           05 B-NUM    PIC 9(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF      PIC X VALUE "N".
       01  B-NUM-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "A" TO REC-TYPE
           MOVE "HELLO" TO A-DATA
           WRITE REC-A
           MOVE "B" TO B-TYPE
           MOVE 12345 TO B-NUM
           WRITE REC-B
           CLOSE TFILE
           OPEN INPUT TFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ TFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF TYPE-A
                           DISPLAY "A " A-DATA
                       ELSE
                           MOVE B-NUM TO B-NUM-E
                           DISPLAY "B " B-NUM-E
                       END-IF
               END-READ
           END-PERFORM
           CLOSE TFILE
           STOP RUN.
