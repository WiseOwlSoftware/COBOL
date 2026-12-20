      *>--- conformance-case
      *> id: SR-14_9_40_3-9
      *> rules: [SR-14.9.40.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR9 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SRTWORK".
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS I-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  S-REC.
           05  S-KEY   PIC X(3).
           05  S-DATA  PIC X(5).
       FD  IDX-FILE.
       01  I-REC.
           05  I-KEY   PIC X(3).
           05  I-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF      PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS GEN-RECS
               GIVING IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY I-KEY "-" FUNCTION TRIM(I-DATA)
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
       GEN-RECS.
           MOVE "CCC" TO S-KEY
           MOVE "three" TO S-DATA
           RELEASE S-REC
           MOVE "AAA" TO S-KEY
           MOVE "one" TO S-DATA
           RELEASE S-REC
           MOVE "BBB" TO S-KEY
           MOVE "two" TO S-DATA
           RELEASE S-REC.
