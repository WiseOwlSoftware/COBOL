      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-13
      *> rules: [2002-GR-14.8.47.3-13, 2014-GR-14.9.47.3-14]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR13 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PARA.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           CLOSE TFILE
           OPEN INPUT TFILE
           MOVE "KEEP-THIS" TO TREC
           WRITE TREC
           DISPLAY WS-STAT
           DISPLAY TREC
           CLOSE TFILE
           STOP RUN.
