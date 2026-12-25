      *>--- conformance-case
      *> id: move_digits_to_noninteger_and_edited_items
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-all-digits-to-a-noninteger-item and
      *> move-all-digits-to-a-numeric-edited-item:
      *> the same program with a numeric literal in the place of the
      *> figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3)V99.
       01 E PIC ZZZ9.
       01 V-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 9 TO V
           MOVE V TO V-E
           DISPLAY V-E
           MOVE 9 TO E
           DISPLAY E
           STOP RUN.
