      *>--- conformance-case
      *> id: 2002-DOC-B_1-18
      *> rules: [2002-DOC-B.1-18, 2014-DOC-A.1-18]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR5: with checking for EC-PROGRAM-CANCEL-ACTIVE
      *> not enabled, the result of CANCEL of an active program is the
      *> implementor's. DOC-A.1-18: the program is not canceled and the
      *> run unit terminates. BEFORE is written, AFTER is never.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B118A.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2B118B"
           DISPLAY "AFTER-CALL"
           STOP RUN.
       END PROGRAM G2B118A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B118B.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BEFORE"
           CANCEL "G2B118B"
           DISPLAY "AFTER"
           GOBACK.
       END PROGRAM G2B118B.
