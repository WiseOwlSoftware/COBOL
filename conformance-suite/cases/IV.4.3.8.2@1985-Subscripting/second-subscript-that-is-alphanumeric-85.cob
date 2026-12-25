      *>--- conformance-case
      *> id: second-subscript-that-is-alphanumeric-85
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: second-subscript-that-is-alphanumeric-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.2.3 SR5: "Data-name-2 may be qualified and must
      *> be a numeric elementary item representing an integer." Of the
      *> two subscripts of the marked line the first, N, is one, and
      *> the second, S, is of category alphanumeric.
      *> Fails if the first subscript of a list alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  R OCCURS 2 TIMES.
               10  E PIC X OCCURS 2 TIMES.
       01  S PIC X VALUE "1".
       01  N PIC 9 VALUE 2.
       01  M PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY E (N, S).
           STOP RUN.
