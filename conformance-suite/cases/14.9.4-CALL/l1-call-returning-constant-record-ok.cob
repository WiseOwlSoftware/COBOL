      *>--- conformance-case
      *> id: l1-call-returning-constant-record-ok
      *> rules: [SR-14.9.4.3-9, 2014-SR-14.9.4.2-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of l1-call-returning-constant-record: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRETCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC 9(4) VALUE 1234.
       01 N PIC 9(4) VALUE 5678.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "L1CRETCS" RETURNING N
           IF KA = 1234 AND N = 42 DISPLAY "OK" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRETCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 42 TO L
           GOBACK.
       END PROGRAM L1CRETCS.
       END PROGRAM L1CRETCK.
