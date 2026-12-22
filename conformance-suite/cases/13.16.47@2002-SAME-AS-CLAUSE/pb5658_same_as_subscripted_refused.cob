      *>--- conformance-case
      *> id: pb5658_same_as_subscripted_refused
      *> rules: [2002-SR-13.16.47.2-1, 2014-SR-13.18.49.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 refuses a subscript on SAME AS
      *> data-name-1, "Data-name-1 shall not be subscripted.", and
      *> COBOL-2023 a data-name-1 subject to an OCCURS clause.
      *>   cite.py: OK  §2014:13.18.49.2 SR1
      *>   cite.py: OK  §2023:13.18.49.3 SR1
      *> COBOL-2002 admits it (pb5658_same_as_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
       01 C1 SAME AS TA (2).
       PROCEDURE DIVISION.
           DISPLAY C1
           STOP RUN.
