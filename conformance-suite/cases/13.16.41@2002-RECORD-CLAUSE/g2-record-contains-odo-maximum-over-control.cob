      *>--- conformance-case
      *> id: g2-record-contains-odo-maximum-over-control
      *> rules: [2002-SR-13.16.41.2-2, 2002-GR-13.16.41.3-3,
      *>    2014-SR-13.18.43.2-2, SR-13.18.43.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-record-contains-odo-maximum-over: the same
      *> program without the violation. Integer-1 is 12, the size of
      *> FR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECODOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECODOC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F RECORD CONTAINS 12 CHARACTERS.
       01  FR2 PIC X(5).
<<     01  FR.
           05 C  PIC 99.
           05 T  PIC X OCCURS 1 TO 10 DEPENDING ON C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
