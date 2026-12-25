      *>--- conformance-case
      *> id: move-to-an-index-name-85
      *> rules: [1985-GR-IV.4.3.8.2.4-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the source text shows
      *>    the statement that names the index"}
      *> control: move-to-an-index-name-85-control
      *>---
      *> §1985:IV.4.3.8.2.4 GR3: "An index may be modified only by the
      *> PERFORM, SEARCH, and SET statements." The marked line modifies
      *> the index with a MOVE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "AB".
          05 E PIC X OCCURS 2 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 2 TO IX.
           DISPLAY E (IX).
           STOP RUN.
