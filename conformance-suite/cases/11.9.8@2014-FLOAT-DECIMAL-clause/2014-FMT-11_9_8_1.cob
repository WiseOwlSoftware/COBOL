      *>--- conformance-case
      *> id: 2014-FMT-11_9_8_1
      *> rules: [2014-FMT-11.9.8.1]
      *> accept: [2014]
      *> requires: [2014-A.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.8.1 (FLOAT-DECIMAL clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RFFD1"
           CALL "RFFD2"
           CALL "RFFD3"
           CALL "RFFD4"
           CALL "RFFD5"
           CALL "RFFD6"
           STOP RUN.
       END PROGRAM RFFD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD1.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT BINARY-ENCODING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P1"
           GOBACK.
       END PROGRAM RFFD1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD2.
       OPTIONS.
           FLOAT-DECIMAL IS DECIMAL-ENCODING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P2"
           GOBACK.
       END PROGRAM RFFD2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD3.
       OPTIONS.
           FLOAT-DECIMAL HIGH-ORDER-LEFT DECIMAL-ENCODING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P3"
           GOBACK.
       END PROGRAM RFFD3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD4.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING
               HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P4"
           GOBACK.
       END PROGRAM RFFD4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD5.
       OPTIONS.
           FLOAT-DECIMAL HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P5"
           GOBACK.
       END PROGRAM RFFD5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFD6.
       OPTIONS.
           FLOAT-DECIMAL HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P6"
           GOBACK.
       END PROGRAM RFFD6.
