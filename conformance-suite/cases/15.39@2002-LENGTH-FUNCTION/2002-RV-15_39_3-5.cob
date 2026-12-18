      *>--- conformance-case
      *> id: 2002-RV-15_39_3-5
      *> rules: [2002-RV-15.39.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.39.3 RV5 (LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-TAB.
           05  W-ENT OCCURS 2 TIMES.
               10  W-A  PIC X.
               10  W-B  PIC S9(9) COMP SYNCHRONIZED.
               10  W-C  PIC X.
       01  W-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "-" TO W-TAB
           MOVE "Z" TO W-A (2)
           MOVE FUNCTION LENGTH (W-ENT (1)) TO W-LEN
           IF W-TAB (W-LEN + 1 : 1) = "Z"
               DISPLAY "SECOND ENTRY AT LENGTH+1"
           ELSE
               DISPLAY "WRONG OFFSET"
           END-IF
           IF W-TAB (W-LEN : 1) NOT = "Z"
               DISPLAY "LAST BYTE OF ENTRY 1 NOT Z"
           ELSE
               DISPLAY "WRONG LAST BYTE"
           END-IF
           IF FUNCTION LENGTH (W-TAB) = 2 * W-LEN
               DISPLAY "TABLE IS TWO ENTRIES"
           ELSE
               DISPLAY "WRONG TABLE LENGTH"
           END-IF
           STOP RUN.
