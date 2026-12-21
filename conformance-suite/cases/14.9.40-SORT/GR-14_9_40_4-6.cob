      *>--- conformance-case
      *> id: GR-14_9_40_4-6
      *> rules: [GR-14.9.40.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR6 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.40.4 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTPRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SRTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC  PIC X(3).
       FD  OUT-FILE.
       01  OUT-REC PIC X(3).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB" TO IN-REC
           WRITE IN-REC
           MOVE "AAA" TO IN-REC
           WRITE IN-REC
           MOVE "CCC" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT SORT-FILE ON DESCENDING KEY SR-KEY
               USING IN-FILE
               GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
