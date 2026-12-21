      *>--- conformance-case
      *> id: SR-14_9_3_3-1
      *> rules: [SR-14.9.3.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 SR1 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.3.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PTR USAGE POINTER.
       01 B-REC BASED.
          05 B-NAME PIC X(5).
          05 B-NUM PIC 9(3).
       01  B-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE B-REC INITIALIZED RETURNING WS-PTR
           IF WS-PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "ALLOCATED"
              MOVE B-NUM TO B-NUM-E
              DISPLAY "[" B-NAME "]" B-NUM-E
              MOVE "HELLO" TO B-NAME
              MOVE 42 TO B-NUM
              DISPLAY B-REC
              FREE WS-PTR
           END-IF
           STOP RUN.
