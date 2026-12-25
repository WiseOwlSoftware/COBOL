      *>--- conformance-case
      *> id: value-of-item-of-an-index-group-85-control
      *> rules: [1985-SR-VII.3.9.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of value-of-item-of-an-index-group-85: the item
      *> of the VALUE OF clause belongs to a group of usage DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607VOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M607VOC.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS A-ID.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  G-IX USAGE IS INDEX.
           05  A-IX.
       01  G-ID USAGE IS DISPLAY.
           05  A-ID PIC X(9) VALUE "FILE3".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
