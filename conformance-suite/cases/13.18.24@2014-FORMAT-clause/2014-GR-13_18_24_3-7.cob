      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-7
      *> rules: [2014-GR-13.18.24.3-7]
      *> accept: [2014]
      *> requires: [A.1-84, A.3-23, A.4.8]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR7 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> An item no phrase selects is transferred as is: the same
      *> description without the FORMAT clause reads it back.
      *> NOT PORTABLE: it shows the sizes of binary, packed-decimal and
      *> bit items, the implementor's, and reads the file without its
      *> FORMAT clause, whose medium may hold "any control information
      *> that may be necessary for presentation or printing"
      *> (§2014:13.18.24.3 GR10). What every implementation shows of GR7
      *> is in the test format_roundtrip_bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D7ASIS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d7c.dat" ORGANIZATION SEQUENTIAL.
           SELECT G ASSIGN TO "d7c.dat" ORGANIZATION SEQUENTIAL.
           SELECT H ASSIGN TO "d7n.dat" ORGANIZATION SEQUENTIAL.
           SELECT J ASSIGN TO "d7n.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC.
           05 F-TEXT  PIC X(3).
           05 F-BIN   PIC S9(4) COMP.
           05 F-PACK  PIC S9(5)V99 PACKED-DECIMAL.
           05 F-BITS  PIC 1(8) USAGE BIT.
       FD  G RECORD VARYING FROM 1 TO 80 CHARACTERS
           DEPENDING ON WS-LEN.
       01  G-REC.
           05 G-TEXT  PIC X(3).
           05 G-BIN   PIC S9(4) COMP.
           05 G-PACK  PIC S9(5)V99 PACKED-DECIMAL.
           05 G-BITS  PIC 1(8) USAGE BIT.
       FD  H RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT NUMERIC DATA.
       01  H-REC.
           05 H-TEXT  PIC X(3).
           05 H-ZONED PIC S9(3).
       FD  J RECORD VARYING FROM 1 TO 80 CHARACTERS
           DEPENDING ON WS-LEN.
       01  J-REC.
           05 J-TEXT  PIC X(3).
           05 J-ZONED PIC S9(3).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F H
           MOVE "ABC" TO F-TEXT H-TEXT
           MOVE -300 TO F-BIN
           MOVE -1234.56 TO F-PACK
           MOVE B"10110010" TO F-BITS
           MOVE -12 TO H-ZONED
           WRITE F-REC
           WRITE H-REC
           CLOSE F H
           OPEN INPUT G J
           READ G
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "CHARACTER " WS-LEN-E
           IF G-TEXT = "ABC" AND G-BIN = -300 AND G-PACK = -1234.56
                   AND G-BITS = B"10110010"
               DISPLAY "AS IS"
           ELSE
               DISPLAY "CONVERTED"
           END-IF
           READ J
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "NUMERIC " WS-LEN-E
           IF J-TEXT = "ABC" AND J-ZONED = -12
               DISPLAY "AS IS"
           ELSE
               DISPLAY "CONVERTED"
           END-IF
           CLOSE G J
           STOP RUN.
