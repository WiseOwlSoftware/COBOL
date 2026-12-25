      *>--- conformance-case
      *> id: GR-14_9_3_4-10
      *> rules: [GR-14.9.3.4-10, 2014-GR-14.9.3.3-10, GR-8.6.5-p1,
      *>    2002-GR-14.8.3.3-10, 2002-GR-8.6.4-p1, 2014-GR-8.6.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.4 GR10 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.3.4 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER GLOBAL.
       01 MREC BASED.
          05 MTXT PIC X(5).
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           SET ADDRESS OF MREC TO PTR
           DISPLAY MTXT
           FREE PTR
           IF PTR = NULL
              DISPLAY "FREED"
           ELSE
              DISPLAY "NOT FREED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SREC BASED.
          05 STXT PIC X(5).
       PROCEDURE DIVISION.
           ALLOCATE SREC RETURNING PTR
           MOVE "HELLO" TO STXT
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
