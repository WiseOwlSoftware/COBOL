      *>--- conformance-case
      *> id: pb5658_odo_subscript_not_literal
      *> rules: [2002-SR-13.16.36.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the OCCURS DEPENDING ON subscript is the data-
      *> name N1. WiseOwl COBOL requires each subscript of a clause's
      *> data-name-n to be an integer literal (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT), COBOL7354: the count's place is fixed when
      *> the program is compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (N1).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
