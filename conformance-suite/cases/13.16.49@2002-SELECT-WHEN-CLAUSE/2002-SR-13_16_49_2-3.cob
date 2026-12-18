      *>--- conformance-case
      *> id: 2002-SR-13_16_49_2-3
      *> rules: [2002-SR-13.16.49.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.49.2 SR3 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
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
       FD  F1.
       01  REC-A SELECT WHEN IS-A.
           05  REC-TYPE        PIC X.
               88  IS-A        VALUE "A".
               88  IS-B        VALUE "B".
           05  A-DATA          PIC X(9).
       01  REC-B SELECT WHEN IS-B.
           05  B-TYPE          PIC X.
           05  B-DATA          PIC X(9).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG            PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AFIRST" TO REC-A
           WRITE REC-A
           MOVE "BSECOND" TO REC-B
           WRITE REC-B
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL EOF-FLAG = "Y"
               READ F1
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       IF IS-A
                           DISPLAY "A:" A-DATA(1:5)
                       END-IF
                       IF IS-B
                           DISPLAY "B:" B-DATA(1:6)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
