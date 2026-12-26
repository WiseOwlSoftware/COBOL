      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-11
      *> rules: [2002-GR-14.8.37.3-11, 2014-GR-14.9.37.3-11,
      *>    GR-14.9.41.4-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.3 GR11 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> FIRST: "the file position indicator is set to the relative
      *> record number of the first existing logical record" - record 3,
      *> though 5 was written first and WS-KEY held 9; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STFIRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "STRTF1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
           SELECT EMP-F ASSIGN TO "STRTF2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY2.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  REL-REC PIC X(10).
       FD  EMP-F.
       01  EMP-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-F
           MOVE 5 TO WS-KEY
           MOVE "REC FIVE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 5 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "REC THREE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE REL-F
           OPEN INPUT REL-F
           MOVE 9 TO WS-KEY
           START REL-F FIRST
               INVALID KEY DISPLAY "START INVALID"
               NOT INVALID KEY DISPLAY "START OK"
           END-START
           READ REL-F NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY REL-REC
                          IF WS-KEY = 3
                              DISPLAY "KEY 3"
                          ELSE
                              DISPLAY "KEY NOT 3"
                          END-IF
           END-READ
           CLOSE REL-F
           OPEN OUTPUT EMP-F
           CLOSE EMP-F
           OPEN INPUT EMP-F
           START EMP-F FIRST
               INVALID KEY DISPLAY "EMPTY INVALID"
               NOT INVALID KEY DISPLAY "EMPTY WRONG"
           END-START
           CLOSE EMP-F
           STOP RUN.
