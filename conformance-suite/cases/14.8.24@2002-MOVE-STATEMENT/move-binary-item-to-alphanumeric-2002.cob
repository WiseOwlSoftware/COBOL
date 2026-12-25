      *>--- conformance-case
      *> id: move-binary-item-to-alphanumeric-2002
      *> rules: [2002-SR-14.8.24.2-8]
      *> flag: {kind: syntax, at: [2002]}
      *> control: move_binary_item_to_numeric_edited_2002
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.2 SR8: where the sending operand is of usage
      *> binary-char, binary-short, binary-long or binary-double,
      *> "identifier-2 shall be a numeric or numeric-edited item". X
      *> is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBLA02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG.
       01 X PIC X(5).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO B
<<       MOVE B TO X
           DISPLAY "MOVED"
           STOP RUN.
