      *>--- conformance-case
      *> id: SR-12_4_5_8_3-4
      *> rules: [SR-12.4.5.8.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.8.3 SR4 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.5.8.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTAT01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "FSTAT01F"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC            PIC X(10).
       WORKING-STORAGE SECTION.
       01  B-FS            PIC XX BASED.
       01  WS-FS           PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           DISPLAY "OPEN-O " WS-FS
           MOVE "ABCDEFGHIJ" TO TREC
           WRITE TREC
           DISPLAY "WRITE " WS-FS
           CLOSE TFILE
           DISPLAY "CLOSE " WS-FS
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY "READ1 " WS-FS " " TREC
           READ TFILE
           DISPLAY "READ2 " WS-FS
           CLOSE TFILE
           STOP RUN.
