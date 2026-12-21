      *>--- conformance-case
      *> id: SR-12_4_5_12_3-5
      *> rules: [SR-12.4.5.12.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.12.3 SR5 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.4.5.12.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKEYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RKEYN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS NUM-KEY SOURCE IS KEY-A
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 KEY-A    PIC X(3).
           05 REC-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "AAA" TO KEY-A
           MOVE "ONE" TO REC-DATA
           WRITE IDX-REC
           MOVE "BBB" TO KEY-A
           MOVE "TWO" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "BBB" TO KEY-A
           READ IDX-FILE KEY IS NUM-KEY
           DISPLAY KEY-A " " REC-DATA " " FS
           MOVE "AAA" TO KEY-A
           READ IDX-FILE KEY IS NUM-KEY
           DISPLAY KEY-A " " REC-DATA " " FS
           CLOSE IDX-FILE
           STOP RUN.
