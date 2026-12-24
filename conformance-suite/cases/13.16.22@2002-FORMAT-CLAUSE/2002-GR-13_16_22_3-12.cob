      *>--- conformance-case
      *> id: 2002-GR-13_16_22_3-12
      *> rules: [2002-GR-13.16.22.3-12, 2014-GR-13.18.24.3-12]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.3 GR12 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR12: all FDs of an external file connector shall
      *> specify the same FORMAT clause; both FDs here say FORMAT
      *> CHARACTER DATA, the permitted form; what the text leaves to the
      *> implementor, which this test does not show: GR10 'The
      *> implementor shall specify the representation produced'; GR11
      *> restores read-back data 'except for exclusions specified by the
      *> implementor'. Whether XREC reads back as HELLO is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XFILE ASSIGN TO "FMTDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XFILE IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
           FORMAT CHARACTER DATA.
       01  XREC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT XFILE
           MOVE "HELLO" TO XREC
           WRITE XREC
           CALL "FMTSUB"
           CLOSE XFILE
           DISPLAY "END"
           STOP RUN.
       END PROGRAM FMTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XFILE ASSIGN TO "FMTDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XFILE IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
           FORMAT CHARACTER DATA.
       01  XREC PIC X(10).
       PROCEDURE DIVISION.
           MOVE "WORLD" TO XREC
           WRITE XREC
           DISPLAY "SUB WROTE"
           GOBACK.
       END PROGRAM FMTSUB.
