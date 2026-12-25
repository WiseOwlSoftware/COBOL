      *>--- conformance-case
      *> id: suppress-when-alphanumeric-for-a-national-key
      *> rules: [SR-12.4.5.6.3-7]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control:
      *>    suppress-when-alphanumeric-for-a-national-key-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR7: Literal-1 "shall be of the same category
      *> as data-name-1 or data-name-2". The key R-NAT is of the
      *> category national and the literal is alphanumeric. Fails if
      *> the literal is converted, as in a MOVE statement, and only the
      *> other direction is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SUPNK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
<<             ALTERNATE RECORD KEY IS R-NAT SUPPRESS WHEN "555".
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
