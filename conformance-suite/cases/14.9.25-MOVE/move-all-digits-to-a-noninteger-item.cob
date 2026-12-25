      *>--- conformance-case
      *> id: move-all-digits-to-a-noninteger-item
      *> rules: [SR-14.9.25.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move_digits_to_noninteger_and_edited_items
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR5: an ALL "literal" of digits may go to an
      *> integer numeric item; "In all other cases, the move of an
      *> alphanumeric figurative constant (SPACE, QUOTE, HIGH-VALUE,
      *> LOW-VALUE, ALL "literal", or ALL symbolic-character) to either a
      *> numeric item or a numeric-edited item is prohibited."
      *> V is numeric and not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVALLV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3)V99.
       01 E PIC ZZZ9.
       01 V-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "9" TO V
           MOVE V TO V-E
           DISPLAY V-E
           MOVE 9 TO E
           DISPLAY E
           STOP RUN.
