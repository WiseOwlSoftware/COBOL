      *>--- conformance-case
      *> id: SR-14_9_40_3-9
      *> rules: [SR-14.9.40.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR9: for an indexed file-name-3 "the first
      *> specification of data-name-1 shall be associated with an ASCENDING
      *> phrase and the data item referenced by that data-name-1 shall begin
      *> at the same byte location within its record and occupy the same
      *> number of bytes as the prime record key for that file." S-KEY and
      *> I-KEY are both the first three bytes of their records.
      *> Fails if the compiler refuses the indexed file, or does not write
      *> the three records to it in key order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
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
