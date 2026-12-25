      *>--- conformance-case
      *> id: national-literal-of-161-positions-control
      *> rules: [2002-SR-8.3.1.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of national-literal-of-161-positions: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAT161-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAA"
               TO W.
           DISPLAY "OK".
           STOP RUN.
