      *>--- conformance-case
      *> id: l1c25-rewrite-lock-phrase-automatic-control
      *> rules: [SR-14.9.35.3-4, 2014-SR-14.9.33.2-4,
      *>    2002-SR-14.8.33.2-5]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c25-rewrite-lock-phrase-automatic:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25N4-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X-FILE ASSIGN TO "L1C25N4.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD X-FILE.
       01 X-REC.
          05 X-KEY  PIC X(4).
          05 X-DATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT X-FILE.
           MOVE "K001" TO X-KEY.
           WRITE X-REC.
           CLOSE X-FILE.
           OPEN I-O X-FILE.
           READ X-FILE.
           REWRITE X-REC.
           CLOSE X-FILE.
           DISPLAY "OK"
           STOP RUN.
