      *>--- conformance-case
      *> id: pb1356-replace-produces-replace-control
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1356-replace-produces-replace: the result is a
      *> DISPLAY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1356RRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE ==XX1== BY ==DISPLAY==. XX1 AAA.
           DISPLAY "END".
           STOP RUN.
