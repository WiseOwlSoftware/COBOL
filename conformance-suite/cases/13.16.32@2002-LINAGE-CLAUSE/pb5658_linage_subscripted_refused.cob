      *>--- conformance-case
      *> id: pb5658_linage_subscripted_refused
      *> rules: [2002-SR-13.16.32.2-1, 2014-SR-13.18.34.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on the LINAGE data-names: "shall not be subscripted" and "shall
      *> not be subject to any OCCURS clauses".
      *>   cite.py: OK  §2014:13.18.34.2 SR1
      *>   cite.py: OK  §2023:13.18.34.3 SR1
      *> COBOL-85 admits no subscript on a data-name of a general format
      *> unless the format's rules permit it.
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_linage_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-F ASSIGN TO "P5658L2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD LIN-F LINAGE IS LN (2) LINES.
       01 LIN-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LNT.
          05 LN PIC 99 OCCURS 3.
       PROCEDURE DIVISION.
           OPEN OUTPUT LIN-F CLOSE LIN-F
           STOP RUN.
