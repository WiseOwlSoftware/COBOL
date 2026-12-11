      *>--- conformance-case
      *> id: pb5658_linage_table_unsubscripted
      *> rules: [2002-SR-13.16.32.2-1, 2002-SR-8.4.1.2.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> LINAGE IS T-LINES names a table element without its
      *> subscript. COBOL-2002 states no OCCURS exclusion for the
      *> LINAGE data-names: they "may be qualified and shall reference
      *> elementary unsigned numeric integer data items".
      *>   cite.py: OK  §2002:13.16.32.2 SR1
      *> A table element reference shall be subscripted, and a LINAGE
      *> operand is none of the listed exceptions, so the refusal is
      *> the subscript count, COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> The 85, 2014 and 2023 refusal of the same program is
      *> cases/13.18.34-LINAGE/pb489-linage-operand-under-occurs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658L3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-F ASSIGN TO "P5658L3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD LIN-F LINAGE IS T-LINES LINES.
       01 LIN-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 T-TAB.
          05 T-LINES PIC 99 OCCURS 3.
       PROCEDURE DIVISION.
           OPEN OUTPUT LIN-F CLOSE LIN-F
           STOP RUN.
