      *>--- conformance-case
      *> id: subscript-data-item-numeric-elementary-85-control
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of subscript-data-item-that-is-alphanumeric-85 and
      *> subscript-data-item-that-is-a-group-85: the same program with a
      *> numeric elementary item as subscript. HN is 3: the third
      *> element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBNUMEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  E PIC X OCCURS 4 TIMES.
       01  S PIC X VALUE "3".
       01  H.
           05  HN PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY E (HN).
           STOP RUN.
