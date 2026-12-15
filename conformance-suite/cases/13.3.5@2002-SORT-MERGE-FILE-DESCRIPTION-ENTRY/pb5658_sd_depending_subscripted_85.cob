      *>--- conformance-case
      *> id: pb5658_sd_depending_subscripted_85
      *> rules: [2002-FMT-13.3.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-85 the sort-merge file description
      *> entry's DEPENDING ON data-name-1 takes no subscript: a
      *> data-name in a general format "represents a word which must
      *> not be reference-modified, subscripted, or qualified unless
      *> specifically permitted by the rules of the format".
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_sd_depending_subscripted); the
      *> refusal at 85 is COBOL2024.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658S8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P5658S8.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON LN (2).
       01 SW-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LNT.
          05 LN PIC 99 OCCURS 2.
       PROCEDURE DIVISION.
           STOP RUN.
