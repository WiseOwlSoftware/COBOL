      *>--- conformance-case
      *> id: 2002-GR-13_16_22_3-10
      *> rules: [2002-GR-13.16.22.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.3 GR10 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What representation, including any control
      *> information, does the implementor specify for records produced
      *> under a FORMAT clause? Can any portable program observe it?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FMTTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC              PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC               PIC X(10).
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABC 123" TO OUT-REC
           WRITE OUT-REC
           MOVE "XYZ" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE INTO WS-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "[" WS-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
