      *>--- conformance-case
      *> id: move_dynamic_length_item_to_itself
      *> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR6 and §2014:14.9.24.3 GR6 on a
      *> variable-length data item that is both operands: "the result
      *> of execution of the statement is the same as if the content
      *> of the sending operand had been moved to a temporary
      *> fixed-length data item". So the item keeps its five
      *> characters and its length; a receiver that is emptied first
      *> would lose them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVSELF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 20.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "HELLO" TO D
           MOVE D TO D
           MOVE FUNCTION LENGTH (D) TO E
           DISPLAY "[" D "]" E
           STOP RUN.
