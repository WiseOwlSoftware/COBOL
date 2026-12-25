      *>--- conformance-case
      *> id: SR-12_4_5_7_3-8
      *> rules: [SR-12.4.5.7.3-8, 2014-GR-12.4.4.4.3-2,
      *>    2014-GR-14.9.47.3-35, GR-14.9.51.4-38, 2002-GR-14.8.47.3-34, 2002-GR-12.3.4.4.3-2, GR-12.4.5.5.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR8 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:12.4.5.7.4 GR6) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REVALPHA IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXFILE ASSIGN TO "CSEQIDX.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS REC-KEY
               COLLATING SEQUENCE OF REC-KEY IS REVALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  IXFILE.
       01  IX-REC.
           05 REC-KEY  PIC X.
           05 REC-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXFILE
           MOVE "C" TO REC-KEY
           MOVE "ONE" TO REC-DATA
           WRITE IX-REC
           MOVE "B" TO REC-KEY
           MOVE "TWO" TO REC-DATA
           WRITE IX-REC
           MOVE "A" TO REC-KEY
           MOVE "SIX" TO REC-DATA
           WRITE IX-REC
           CLOSE IXFILE
           OPEN INPUT IXFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IXFILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY REC-KEY " " REC-DATA
               END-READ
           END-PERFORM
           CLOSE IXFILE
           STOP RUN.
