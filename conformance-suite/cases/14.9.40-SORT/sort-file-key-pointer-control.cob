      *>--- conformance-case
      *> id: sort-file-key-pointer-control
      *> rules: [SR-14.9.40.3-6, 2002-SR-14.8.36.2-6,
      *>    2014-SR-14.9.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1173-sort-file-key-pointer: the key SPK is
      *> numeric. The input file holds no record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fp.tmp".
           SELECT IN1 ASSIGN TO "pb1173fpi.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       01 SPK PIC 9(8).
       FD IN1.
       01 IR PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           CLOSE IN1
           SORT SW ASCENDING KEY SPK USING IN1
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "OK"
           STOP RUN.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE".
