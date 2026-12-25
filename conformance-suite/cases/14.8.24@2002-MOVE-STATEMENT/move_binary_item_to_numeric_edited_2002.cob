      *>--- conformance-case
      *> id: move_binary_item_to_numeric_edited_2002
      *> rules: [2002-SR-14.8.24.2-8]
      *> accept: [2002]
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> The control of move-binary-item-to-alphanumeric-2002: the
      *> receiving item is numeric-edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBLE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG.
       01 X PIC X(5).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO B
           MOVE B TO E
           DISPLAY "[" E "]"
           STOP RUN.
