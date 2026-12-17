      *>--- conformance-case
      *> id: 2002-GR-9_1_13-3
      *> rules: [2002-GR-9.1.13-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.13 GR3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RELF-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RELF.
       RELF-ERR-PARA.
           DISPLAY "DECLARATIVE " WS-FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO REL-REC
           WRITE REL-REC
           MOVE "SECOND" TO REL-REC
           WRITE REL-REC
               NOT INVALID KEY DISPLAY "NOT INVALID"
           END-WRITE
           DISPLAY "AFTER WRITE"
           CLOSE RELF
           STOP RUN.
