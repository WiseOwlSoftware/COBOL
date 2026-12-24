      *>--- conformance-case
      *> id: c13r-picture-a-usage-national-flagged
      *> rules: [2002-SR-13.16.38.2-27, 2014-SR-13.18.40.2-28,
      *>     SR-13.18.40.3-30]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR30 "The symbols 'A' and 'X' shall not be
      *> specified in character-string-1 when a USAGE NATIONAL clause is
      *> specified for the subject of the entry."
      *> The entry has A and USAGE NATIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPANA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N31 PIC 9(31).
       01  E31 PIC Z(30)9.
       01  B1 PIC B/9.
       01  N1 PIC N(3) USAGE NATIONAL.
<<     01  N2 PIC A(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
