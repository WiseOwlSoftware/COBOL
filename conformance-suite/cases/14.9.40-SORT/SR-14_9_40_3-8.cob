      *>--- conformance-case
      *> id: SR-14_9_40_3-8
      *> rules: [SR-14.9.40.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR8 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SORTIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SORTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT WORK-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD IN-FILE.
       01 IN-REC PIC X(3).
       FD OUT-FILE.
       01 OUT-REC PIC X(3).
       SD WORK-FILE.
       01 WORK-REC.
          05 WORK-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB" TO IN-REC
           WRITE IN-REC
           MOVE "CCC" TO IN-REC
           WRITE IN-REC
           MOVE "AAA" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT WORK-FILE ON ASCENDING KEY WORK-KEY
               USING IN-FILE GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
              READ OUT-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY OUT-REC
              END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
