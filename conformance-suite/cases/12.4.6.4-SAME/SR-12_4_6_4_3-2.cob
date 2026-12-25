      *>--- conformance-case
      *> id: SR-12_4_6_4_3-2
      *> rules: [SR-12.4.6.4.3-2, 2014-GR-12.4.6.3-2, FMT-12.4.6.4.2,
      *>    GR-12.4.6.4.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR2 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SAMEA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "SAMEB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FILE-A FILE-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(5).
       FD  FILE-B.
       01  REC-B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A FILE-B
           MOVE "HELLO" TO REC-A
           DISPLAY REC-B
           WRITE REC-A
           CLOSE FILE-A FILE-B
           DISPLAY "DONE"
           STOP RUN.
