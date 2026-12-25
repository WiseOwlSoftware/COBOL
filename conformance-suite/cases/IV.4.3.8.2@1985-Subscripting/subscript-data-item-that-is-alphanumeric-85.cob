      *>--- conformance-case
      *> id: subscript-data-item-that-is-alphanumeric-85
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: subscript-data-item-numeric-elementary-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.2.3 SR5: "Data-name-2 may be qualified and must
      *> be a numeric elementary item representing an integer." S, the
      *> subscript of the marked line, is an elementary item of category
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  E PIC X OCCURS 4 TIMES.
       01  S PIC X VALUE "3".
       01  H.
           05  HN PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY E (S).
           STOP RUN.
