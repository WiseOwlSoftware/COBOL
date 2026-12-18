      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-5
      *> rules: [2002-SR-12.3.4.6.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR5 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               COLLATING SEQUENCE OF REC-KEY IS ASC.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(2).
           05 REC-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "B1" TO REC-KEY
           MOVE "RECB" TO REC-DATA
           WRITE IDX-REC
           MOVE "A2" TO REC-KEY
           MOVE "RECA" TO REC-DATA
           WRITE IDX-REC
           MOVE "12" TO REC-KEY
           MOVE "REC1" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY REC-KEY " " REC-DATA
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
