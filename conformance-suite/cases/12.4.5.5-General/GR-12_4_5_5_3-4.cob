      *>--- conformance-case
      *> id: GR-12_4_5_5_3-4
      *> rules: [GR-12.4.5.5.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.5.3 GR4 (General). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC         PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-KEY          PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAA" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBB" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCC" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "RANDOM FAILED"
               NOT INVALID KEY DISPLAY "RANDOM " REL-REC
           END-READ
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "NEXT FAILED"
               NOT AT END DISPLAY "NEXT " REL-REC
           END-READ
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY "EXTRA " REL-REC
           END-READ
           CLOSE REL-FILE
           STOP RUN.
