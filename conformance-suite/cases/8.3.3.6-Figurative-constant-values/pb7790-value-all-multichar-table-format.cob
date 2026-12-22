      *>--- conformance-case
      *> id: pb7790-value-all-multichar-table-format
      *> rules: [2002-SR-8.3.1.2.5.2-3, 2014-SR-8.3.1.2.5.2-3,
      *>     SR-8.3.3.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7790_value_all_one_character_edited
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.2 SR3, §2014:8.3.1.2.5.2 SR3 and
      *> §2023:8.3.3.6.3 SR3: "If the length of literal-1 is greater
      *> than one, it is not permitted to be associated with a numeric
      *> or numeric-edited item."
      *> The subject of the entry is the item the literal is associated
      *> with: §2002:13.16.61.2 SR8 and §2014:13.18.63.2 SR8 speak of "a
      *> literal associated with an alphanumeric-edited, numeric-edited,
      *> or national-edited item".
      *> Here the table format of the VALUE clause associates it with the
      *> elements the subscripts name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7790E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
<<         05 A PIC ZZ99 OCCURS 3 VALUES ARE ALL "12" FROM (1) TO (3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T.
           STOP RUN.
