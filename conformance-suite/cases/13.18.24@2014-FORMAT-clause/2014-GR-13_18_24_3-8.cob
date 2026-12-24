      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-8
      *> rules: [2014-GR-13.18.24.3-8]
      *> accept: [2014]
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.24.3 GR8 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Output formatting does not appear in the record area.
      *> F shares its record area with H, so the record is still there
      *> after the WRITE. Fails if the area then holds the formatted
      *> text: a sign apart, or the binary number as digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D8AREA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d8.dat" ORGANIZATION SEQUENTIAL.
           SELECT H ASSIGN TO "d8h.dat" ORGANIZATION SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F H.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       01  F-REC.
           05 F-ZONED PIC S9(4).
           05 F-BIN   PIC S9(4) COMP.
           05 F-TEXT  PIC X(3).
       FD  H.
       01  H-REC PIC X(9).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F H
           MOVE -12 TO F-ZONED
           MOVE -300 TO F-BIN
           MOVE "XYZ" TO F-TEXT
           WRITE F-REC
           IF F-ZONED = -12 AND F-BIN = -300 AND F-TEXT = "XYZ"
               DISPLAY "RECORD AREA INTERNAL"
           ELSE
               DISPLAY "RECORD AREA CHANGED"
           END-IF
           CLOSE F H
           STOP RUN.
