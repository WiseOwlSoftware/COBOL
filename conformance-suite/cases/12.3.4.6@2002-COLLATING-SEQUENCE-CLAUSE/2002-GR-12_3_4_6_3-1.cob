      *>--- conformance-case
      *> id: 2002-GR-12_3_4_6_3-1
      *> rules: [2002-GR-12.3.4.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.3 GR1 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-AB IS "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXFILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               COLLATING SEQUENCE IS REV-AB.
       DATA DIVISION.
       FILE SECTION.
       FD  IXFILE.
       01  IX-REC.
           05 REC-KEY  PIC X.
           05 REC-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXFILE
           MOVE "A" TO REC-KEY
           MOVE "ALPHA" TO REC-DATA
           WRITE IX-REC
           MOVE "B" TO REC-KEY
           MOVE "BRAVO" TO REC-DATA
           WRITE IX-REC
           CLOSE IXFILE
           OPEN INPUT IXFILE
           READ IXFILE NEXT RECORD
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY REC-KEY " " REC-DATA
           END-READ
           READ IXFILE NEXT RECORD
               AT END DISPLAY "EOF2"
               NOT AT END DISPLAY REC-KEY " " REC-DATA
           END-READ
           CLOSE IXFILE
           STOP RUN.
