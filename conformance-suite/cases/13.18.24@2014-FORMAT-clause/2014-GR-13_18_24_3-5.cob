      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-5
      *> rules: [2014-GR-13.18.24.3-5, 2014-FMT-13.18.24.1,
      *>    GR-13.18.24.4-5, 2002-GR-13.16.22.3-5]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: a bit item has no sign, so nothing on the medium
      *> must show that it is selected (§2023:13.18.24.4 GR8, GR10).
      *> This pins WiseOwl's representation: a character for each bit.
      *> §2014:13.18.24.3 GR5 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> BIT selects usage bit items, one character per bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D5BIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d5bit.dat" ORGANIZATION SEQUENTIAL.
           SELECT G ASSIGN TO "d5bit.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT BIT DATA.
       01  F-REC.
           05 F-A PIC 1(3) USAGE BIT.
           05 F-B PIC 1(4) USAGE BIT.
           05 F-C PIC X(2).
       FD  G RECORD VARYING FROM 1 TO 80 CHARACTERS
           DEPENDING ON WS-LEN.
       01  G-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE B"101" TO F-A
           MOVE B"0110" TO F-B
           MOVE "OK" TO F-C
           WRITE F-REC
           CLOSE F
           OPEN INPUT G
           READ G
           DISPLAY "[" G-REC(1:WS-LEN) "]"
           CLOSE G
           STOP RUN.
