      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-31
      *> rules: [GR-14.9.51.4-35, 2002-GR-14.8.47.3-31,
      *>     2014-GR-14.9.47.3-32]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.4 GR35 is the same rule in 2023. Fails if the
      *> records come in the native order of their keys.
      *> §2002:14.8.47.3 GR31 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "WRKEYIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               COLLATING SEQUENCE IS REV-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  REC.
           05 REC-KEY  PIC X(3).
           05 REC-DATA PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "AAA" TO REC-KEY
           MOVE "A1" TO REC-DATA
           WRITE REC INVALID KEY DISPLAY "BAD AAA" END-WRITE
           MOVE "CCC" TO REC-KEY
           MOVE "C1" TO REC-DATA
           WRITE REC INVALID KEY DISPLAY "BAD CCC" END-WRITE
           MOVE "BBB" TO REC-KEY
           MOVE "B1" TO REC-DATA
           WRITE REC INVALID KEY DISPLAY "BAD BBB" END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY REC-KEY " " REC-DATA
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
