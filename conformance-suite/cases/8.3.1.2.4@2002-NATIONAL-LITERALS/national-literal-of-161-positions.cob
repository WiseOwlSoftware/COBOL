      *>--- conformance-case
      *> id: national-literal-of-161-positions
      *> rules: [2002-SR-8.3.1.2.4.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: national-literal-of-161-positions-control
      *>---
      *> §2002:8.3.1.2.4.2 SR1: the length of a national literal "shall
      *> be greater than zero and less than or equal to 160 national
      *> character positions". The one that begins on the marked line
      *> has 161.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAT161.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
               "AAAAAAAAAAAAAAAAAAAAAAAAAA"
               TO W.
           DISPLAY "OK".
           STOP RUN.
