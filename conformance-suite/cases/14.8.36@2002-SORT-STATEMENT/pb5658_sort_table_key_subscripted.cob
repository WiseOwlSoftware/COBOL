      *>--- conformance-case
      *> id: pb5658_sort_table_key_subscripted
      *> rules: [2002-SR-14.8.36.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the table SORT's key data-name names the key
      *> data item of every table element: "the table element containing
      *> the key data item with the lower value has the lower occurrence
      *> number".
      *>   cite.py: OK  §2002:14.8.36.3 GR18
      *> A subscript names one element's key data item, so WiseOwl COBOL
      *> refuses it at COBOL-2002 (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT); COBOL-2014 and COBOL-2023 say so outright: "Key
      *> data items shall not be subscripted", "Key data names shall not
      *> be subscripted".
      *>   cite.py: OK  §2014:14.9.36.2 SR14b
      *>   cite.py: OK  §2023:14.9.40.3 SR14b
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT.
          05 TE OCCURS 3.
             10 TK PIC 9.
       PROCEDURE DIVISION.
           SORT TE ON ASCENDING KEY TK (1)
           DISPLAY TT
           STOP RUN.
