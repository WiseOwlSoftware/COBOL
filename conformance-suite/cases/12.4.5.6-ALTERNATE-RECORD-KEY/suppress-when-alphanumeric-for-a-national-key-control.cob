      *>--- conformance-case
      *> id: suppress-when-alphanumeric-for-a-national-key-control
      *> rules: [SR-12.4.5.6.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of suppress-when-alphanumeric-for-a-national-key:
      *> the literal is national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPNKK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SUPNKK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-NAT SUPPRESS WHEN N"555".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 R-KEY PIC X(2).
           05 R-NAT PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           DISPLAY "OK"
           STOP RUN.
