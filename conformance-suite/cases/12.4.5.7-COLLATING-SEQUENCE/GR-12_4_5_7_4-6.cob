      *>--- conformance-case
      *> id: GR-12_4_5_7_4-6
      *> rules: [GR-12.4.5.7.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.4 GR6 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXCSQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE OF IDX-KEY IS REV-ALPHA
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X.
           05 IDX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A" TO IDX-KEY
           MOVE "ONE " TO IDX-DATA
           WRITE IDX-REC
           MOVE "B" TO IDX-KEY
           MOVE "TWO " TO IDX-DATA
           WRITE IDX-REC
           MOVE "C" TO IDX-KEY
           MOVE "THRE" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY IDX-KEY " " IDX-DATA
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
