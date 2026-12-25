*>--- conformance-case
*> id: dynamic_length_item
*> rules: [GR-8.5.1.11.3-7, SR-13.18.19.3-3, GR-13.18.19.4-1,
*>    GR-14.9.25.4-8, RV-15.50.4-6, 2014-GR-8.5.1.7-p1,
*>    2014-GR-8.5.4-p1, 2014-DOC-A.4.4-1, 2014-SR-13.18.19.2-3,
*>    2014-GR-14.9.24.3-8, GR-8.5.1.10.1-p1, GR-8.5.1.10.2-p1,
*>    GR-8.5.1.10.4-p1, GR-8.5.1.10.4-p2, SR-8.5.1.11.3-p1,
*>    GR-8.5.1.10.3-p1, GR-8.5.1.11.1-p1, GR-8.5.1.11.1-p2,
*>    2014-GR-13.18.19.3-1, 2014-GR-8.5.1.7.3-p1]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
      *> DYNAMIC LENGTH elementary items (ISO 8.5.1.10 / 13.18.19, COBOL-2014):
      *> a variable-length, minimum-length-zero PIC X string. The current
      *> length varies with each receiving MOVE (8.5.1.10.4 — new length =
      *> sending length); FUNCTION LENGTH returns the current length (15.50.4
      *> r6). Exercises a short literal, a longer literal, a MOVE from a fixed
      *> item, and an empty (zero-length) result. Typed-native: the item IS a
      *> native string, never a byte window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-LENGTH-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D  PIC X DYNAMIC LENGTH LIMIT IS 30.
       01 WS-S  PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-N  PIC 9(2).
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HI" TO WS-D.
           DISPLAY "1[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "1LEN=" WS-N-E.
           MOVE "A LONGER VALUE" TO WS-D.
           DISPLAY "2[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "2LEN=" WS-N-E.
           MOVE WS-S TO WS-D.
           DISPLAY "3[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "3LEN=" WS-N-E.
           MOVE "" TO WS-D.
           DISPLAY "4[" WS-D "]".
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "4LEN=" WS-N-E.
           STOP RUN.
