      *>--- conformance-case
      *> id: GR-14_9_41_4-20
      *> rules: [GR-14.9.41.4-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.4 GR20 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.41.4 GR20) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STFIRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "SQEMPTY"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SQ-FILE.
       01 SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST   PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SQ-FILE
           CLOSE SQ-FILE
           OPEN INPUT SQ-FILE
           START SQ-FILE FIRST
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "OK"
           END-START
           DISPLAY WS-ST
           CLOSE SQ-FILE
           STOP RUN.
