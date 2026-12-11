      *>--- conformance-case
      *> id: pb5658_same_as_table_unsubscripted
      *> rules: [2002-SR-13.16.47.2-1, 2002-SR-8.4.1.2.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - SAME AS TA names a table element without its
      *> subscript; a table element reference shall be subscripted,
      *> COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 2.
             10 TA PIC X(3).
       01 C1 SAME AS TA.
       PROCEDURE DIVISION.
           DISPLAY C1
           STOP RUN.
