      *>--- conformance-case
      *> id: SR-12_4_6_4_3-9
      *> rules: [SR-12.4.6.4.3-9, 2014-SR-12.4.6.2-9, 2014-GR-12.4.6.3-2, GR-12.4.6.4.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR9 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "SAMEFA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "SAMEFB.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FC ASSIGN TO "SAMEFC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME AREA FOR FA FB
           SAME RECORD AREA FOR FA FB FC.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(5).
       FD  FB.
       01  RB PIC X(5).
       FD  FC.
       01  RC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           OPEN OUTPUT FC
           MOVE "ABCDE" TO RC
           DISPLAY RA
           MOVE "VWXYZ" TO RA
           DISPLAY RC
           CLOSE FA
           CLOSE FC
           STOP RUN.
