      *>--- conformance-case
      *> id: SR-13_18_24_3-1
      *> rules: [SR-13.18.24.3-1, 2014-SR-13.18.24.2-1, DOC-A.4.8-1]
      *> accept: {from: 2014}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR1 (FORMAT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.24.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "FMTSEL.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
           FORMAT CHARACTER DATA.
       01  DATA-REC            PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF              PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "HELLO" TO DATA-REC
           WRITE DATA-REC
           MOVE "WORLD" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ DATA-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY DATA-REC(1:5)
               END-READ
           END-PERFORM
           CLOSE DATA-FILE
           DISPLAY "DONE"
           STOP RUN.
