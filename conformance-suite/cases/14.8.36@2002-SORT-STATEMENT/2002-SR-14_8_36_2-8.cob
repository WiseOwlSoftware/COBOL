      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-8
      *> rules: [2002-SR-14.8.36.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR8 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR8:
      *> file-name-2 and file-name-3 shall be described in a file
      *> description entry that is not for a report file and is not a
      *> sort-merge file description entry; FD files permitted; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTPRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SRTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT WORK-FILE ASSIGN TO "SRTWRK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC 9(3).
       FD  OUT-FILE.
       01  OUT-REC PIC 9(3).
       SD  WORK-FILE.
       01  WORK-REC.
           05  WORK-KEY PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE 300 TO IN-REC
           WRITE IN-REC
           MOVE 100 TO IN-REC
           WRITE IN-REC
           MOVE 200 TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT WORK-FILE ON ASCENDING KEY WORK-KEY
               USING IN-FILE
               GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE OUT-REC TO WS-ED
                       DISPLAY WS-ED
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           DISPLAY "DONE"
           STOP RUN.
