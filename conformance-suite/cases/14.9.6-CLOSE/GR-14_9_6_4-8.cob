      *>--- conformance-case
      *> id: GR-14_9_6_4-8
      *> rules: [GR-14.9.6.4-8, 2014-GR-14.9.6.3-8]
      *> accept: {from: 2014}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.4 GR8 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "CLOSETST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC            PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STATUS           PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WORK-FILE
           DISPLAY "OPEN-OUT " WS-STATUS
           MOVE "FIRSTREC" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           DISPLAY "CLOSE-1 " WS-STATUS
           OPEN INPUT WORK-FILE
           DISPLAY "OPEN-IN " WS-STATUS
           MOVE SPACES TO WORK-REC
           READ WORK-FILE
           DISPLAY "READ " WS-STATUS " " WORK-REC
           CLOSE WORK-FILE
           DISPLAY "CLOSE-2 " WS-STATUS
           OPEN EXTEND WORK-FILE
           DISPLAY "OPEN-EXT " WS-STATUS
           CLOSE WORK-FILE
           DISPLAY "CLOSE-3 " WS-STATUS
           STOP RUN.
