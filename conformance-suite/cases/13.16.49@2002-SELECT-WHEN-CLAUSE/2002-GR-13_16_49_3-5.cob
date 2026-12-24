      *>--- conformance-case
      *> id: 2002-GR-13_16_49_3-5
      *> rules: [GR-13.18.51.4-5, 2002-GR-13.16.49.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.3 GR5 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Without CODE-SET or FORMAT, does SELECT WHEN on
      *> REC-A/REC-B take effect for READ/WRITE? If so, what conversion
      *> or other observable effect does it have? The 2002 text leaves
      *> this wholly to the implementor. Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:13.18.51.4 GR5 keeps the rule: the records are written
      *> and read under the description whose condition holds. Fails if
      *> REC-A or REC-B is not found again as it was written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  REC-A SELECT WHEN IS-A.
           05  A-TYPE        PIC X.
               88  IS-A      VALUE "A".
           05  A-DATA        PIC X(5).
       01  REC-B SELECT WHEN OTHER.
           05  B-TYPE        PIC X.
           05  B-DATA        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "A" TO A-TYPE
           MOVE "HELLO" TO A-DATA
           WRITE REC-A
           MOVE "B" TO B-TYPE
           MOVE "WORLD" TO B-DATA
           WRITE REC-B
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END DISPLAY "EOF1"
           END-READ
           IF IS-A
               DISPLAY "A " A-DATA
           ELSE
               DISPLAY "NOT A"
           END-IF
           READ TFILE
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY B-TYPE " " B-DATA
           READ TFILE
               AT END DISPLAY "EOF"
           END-READ
           CLOSE TFILE
           STOP RUN.
