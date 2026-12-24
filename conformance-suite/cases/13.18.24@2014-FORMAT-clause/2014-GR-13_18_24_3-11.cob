      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-11
      *> rules: [2014-GR-13.18.24.3-11]
      *> accept: [2014]
      *> requires: [2014-A.3-10, 2014-A.3-11, 2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.3 GR11 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> National numeric, binary and floating-point items are restored.
      *> portable: unverified
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11RST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d11.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       01  F-REC.
           05 F-NAT   PIC S9(3) USAGE NATIONAL.
           05 F-LONG  USAGE BINARY-LONG SIGNED.
           05 F-FLOAT USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE -12 TO F-NAT
           MOVE -5 TO F-LONG
           MOVE 1.5 TO F-FLOAT
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           INITIALIZE F-REC
           READ F
           IF F-NAT = -12 AND F-LONG = -5 AND F-FLOAT = 1.5
               DISPLAY "RESTORED"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE F
           STOP RUN.
