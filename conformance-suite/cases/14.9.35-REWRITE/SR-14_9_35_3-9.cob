      *>--- conformance-case
      *> id: SR-14_9_35_3-9
      *> rules: [SR-14.9.35.3-9]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR9 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFUNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW-FILE ASSIGN TO "RWFUNC.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD RW-FILE.
       01 RW-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT RW-FILE
           MOVE "abcde" TO RW-REC
           WRITE RW-REC
           CLOSE RW-FILE
           OPEN I-O RW-FILE
           READ RW-FILE
           REWRITE RW-REC FROM FUNCTION UPPER-CASE("hello")
           DISPLAY WS-FS
           CLOSE RW-FILE
           OPEN INPUT RW-FILE
           READ RW-FILE
           DISPLAY RW-REC
           CLOSE RW-FILE
           STOP RUN.
