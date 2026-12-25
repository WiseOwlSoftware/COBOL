      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-24
      *> rules: [2002-GR-14.8.29.3-24, 2014-GR-9.1.12.1-2,
      *>    2014-GR-14.9.29.3-25, 2014-SR-14.9.29.2-6, 2002-GR-9.1.12.1-2,
      *>    GR-9.1.13.2-2, 2002-SR-14.8.29.2-7, SR-14.9.30.3-8,
      *>    GR-14.9.30.4-27]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR24 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDDUP02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "IDXDUP02"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX.
       01  REC.
           05 PK PIC X(3).
           05 AK PIC X(1).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX
           MOVE "001" TO PK
           MOVE "A" TO AK
           WRITE REC
           MOVE "002" TO PK
           MOVE "A" TO AK
           WRITE REC
           MOVE "003" TO PK
           MOVE "B" TO AK
           WRITE REC
           CLOSE IDX
           OPEN INPUT IDX
           MOVE "A" TO AK
           START IDX KEY IS EQUAL TO AK
           DISPLAY "START " FS
           READ IDX
           DISPLAY "READ1 " AK " " FS
           READ IDX
           DISPLAY "READ2 " AK " " FS
           READ IDX
           DISPLAY "READ3 " AK " " FS
           READ IDX
               AT END DISPLAY "EOF " FS
           END-READ
           CLOSE IDX
           STOP RUN.
