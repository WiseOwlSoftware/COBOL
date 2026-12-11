      *>--- conformance-case
      *> id: pb5658_padding_subscripted_refused
      *> rules: [2002-SR-12.3.4.10.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-85 admits no subscript on a data-name of
      *> a general format unless the format's rules permit it.
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_padding_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "P5658P2.DAT"
               ORGANIZATION SEQUENTIAL
               PADDING CHARACTER IS PC (2).
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PCT.
          05 PC PIC X OCCURS 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT SQ CLOSE SQ
           STOP RUN.
