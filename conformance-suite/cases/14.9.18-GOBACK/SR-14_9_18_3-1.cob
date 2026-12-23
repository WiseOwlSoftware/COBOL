      *>--- conformance-case
      *> id: SR-14_9_18_3-1
      *> rules: [SR-14.9.18.3-1, 2014-SR-14.9.17.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.3 SR1 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPGM"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOFILE ASSIGN TO "NOSUCHFL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NOFILE.
       01  NOFILE-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECTION SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NOFILE.
       ERR-PARA.
           DISPLAY "IN DECLARATIVE " WS-FS
           GOBACK.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       SUB-PARA.
           OPEN INPUT NOFILE
           DISPLAY "AFTER OPEN"
           GOBACK.
       END PROGRAM SUBPGM.
