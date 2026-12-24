      *>--- conformance-case
      *> id: GR-9_1_16-p3
      *> rules: [GR-9.1.16-p3]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:9.1.16 (Files). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (checked
      *> against the 2023 text, §2023:9.1.16 p3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMAN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "LOCKMAN.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  LF.
       01  LF-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LF
           MOVE "AAAAA" TO LF-REC
           WRITE LF-REC
           MOVE "BBBBB" TO LF-REC
           WRITE LF-REC
           CLOSE LF
           OPEN I-O LF
           READ LF WITH LOCK
           DISPLAY "READ1 " WS-FS " " LF-REC
           MOVE "CCCCC" TO LF-REC
           REWRITE LF-REC
           DISPLAY "REWRITE " WS-FS
           UNLOCK LF RECORD
           DISPLAY "UNLOCK " WS-FS
           CLOSE LF
           OPEN INPUT LF
           READ LF
           DISPLAY "FINAL1 " LF-REC
           READ LF
           DISPLAY "FINAL2 " LF-REC
           CLOSE LF
           STOP RUN.
