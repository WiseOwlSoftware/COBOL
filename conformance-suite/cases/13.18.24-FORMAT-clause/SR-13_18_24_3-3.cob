      *>--- conformance-case
      *> id: SR-13_18_24_3-3
      *> rules: [SR-13.18.24.3-3, 2014-FMT-13.4.4.1]
      *> accept: {from: 2014}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR3 (FORMAT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.24.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTCHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTCHK.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON WS-LEN
           FORMAT CHARACTER DATA.
       01  F1-REC       PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-LEN       PIC 9(4) VALUE 8.
       01  WS-PTR       USAGE POINTER.
       01  WS-OUT       PIC X(8) VALUE "ABC00123".
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-OUT
           OPEN OUTPUT F1
           WRITE F1-REC FROM WS-OUT
           CLOSE F1
           MOVE SPACES TO F1-REC
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-REC
           IF WS-PTR NOT = NULL
               DISPLAY "PTR SET"
           END-IF
           CLOSE F1
           STOP RUN.
