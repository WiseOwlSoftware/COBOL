      *>--- conformance-case
      *> id: table85-initial-values-of-parts-and-dimensions
      *> rules: [1985-SR-II.4.2-1, 1985-SR-II.4.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:II.4.2 SR1: a series of separate entries may initialize a
      *> table, "each of which specifies the value of an element, or
      *> part of an element, of the table", and "any data description
      *> clause (USAGE, PICTURE, etc.) may be used to complete the
      *> definition". The four entries of WS-SERIES each give one of the
      *> two parts of an element of WS-ROW, and the numeric ones have
      *> the USAGE and the SIGN clause: element 1 is "a" and -12,
      *> element 2 "b" and +34.
      *> §1985:II.4.2 SR2: "All the dimensions of a table may be
      *> initialized by associating the VALUE clause with the
      *> description of the entry defining the entire table." WS-WHOLE
      *> has two lines of three cells: abc and def.
      *> Fails if the value of a part goes to another part or element,
      *> or if the VALUE clause initializes one dimension only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85TV03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SERIES.
           02  FILLER PIC X VALUE "a".
           02  FILLER PIC S9(3) USAGE DISPLAY
               SIGN TRAILING SEPARATE VALUE -12.
           02  FILLER PIC X VALUE "b".
           02  FILLER PIC S9(3) USAGE DISPLAY
               SIGN TRAILING SEPARATE VALUE +34.
       01  WS-SHOWN REDEFINES WS-SERIES.
           02  WS-ROW OCCURS 2.
               03  WS-NAME PIC X.
               03  WS-NUM PIC S9(3) USAGE DISPLAY
                   SIGN TRAILING SEPARATE.
       01  WS-WHOLE VALUE "abcdef".
           02  WS-LINE OCCURS 2.
               03  WS-CELL PIC X OCCURS 3.
       01  WS-Z PIC -ZZ9.
       PROCEDURE DIVISION.
       P-1.
           MOVE WS-NUM (1) TO WS-Z.
           DISPLAY WS-NAME (1) WS-Z.
           MOVE WS-NUM (2) TO WS-Z.
           DISPLAY WS-NAME (2) WS-Z.
           DISPLAY WS-CELL (1, 1) WS-CELL (1, 2) WS-CELL (1, 3) "/"
               WS-CELL (2, 1) WS-CELL (2, 2) WS-CELL (2, 3).
           STOP RUN.
