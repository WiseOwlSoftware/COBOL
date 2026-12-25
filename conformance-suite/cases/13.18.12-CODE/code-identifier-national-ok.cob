      *>--- conformance-case
      *> id: code-identifier-national-ok
      *> rules: [2002-SR-13.16.12.2-2, 2014-SR-13.18.12.2-2,
      *>    SR-13.18.12.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of code-identifier-national: the CODE clause names
      *> the alphanumeric item ALN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEINAT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codeinat.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  NAT PIC N(2) VALUE N"AB".
       01  ALN PIC X(2) VALUE "AB".
       REPORT SECTION.
       RD  R1 CODE IS ALN.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
