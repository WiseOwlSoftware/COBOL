      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p1
      *> rules: [2002-GR-8.5.3-p1, 2014-GR-8.5.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.3 (§2014:8.5.3): "A type is a template that contains
      *> all the characteristics of a data item and its subordinates."
      *> P1 has the lengths of the items of POINT-T and the JUSTIFIED
      *> clause of PY; P2 has the BLANK WHEN ZERO clause of PZ, so a
      *> zero is two spaces.
      *> A compiler that drops one of the clauses where it applies the
      *> TYPE clause shows "A " or 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF.
          05 PX PIC 9(3).
          05 PY PIC X(2) JUSTIFIED RIGHT.
       01 P1 TYPE POINT-T.
       01 ZERO-T TYPEDEF.
          05 PZ PIC 99 BLANK WHEN ZERO.
       01 P2 TYPE ZERO-T.
       PROCEDURE DIVISION.
           MOVE 7 TO PX OF P1
           MOVE "A" TO PY OF P1
           DISPLAY P1
           DISPLAY PY OF P1
           MOVE 0 TO PZ OF P2
           DISPLAY "[" PZ OF P2 "]"
           STOP RUN.
