      *>--- conformance-case
      *> id: pb5658_odo_subscripted_refused
      *> rules: [2002-SR-13.16.36.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on OCCURS DEPENDING ON data-name-1: "Data-name-1 and data-
      *> name-2 shall not be subscripted."
      *>   cite.py: OK  §2014:13.18.38.2 SR2
      *>   cite.py: OK  §2023:13.18.38.3 SR2
      *> COBOL-85 admits no subscript on a data-name of a general format
      *> unless the format's rules permit it.
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_odo_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (2).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
