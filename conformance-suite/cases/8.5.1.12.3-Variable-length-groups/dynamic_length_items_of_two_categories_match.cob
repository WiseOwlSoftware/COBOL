      *>--- conformance-case
      *> id: dynamic_length_items_of_two_categories_match
      *> rules: [GR-8.5.1.12.3-p1, 2014-GR-8.5.1.9.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.3 p1 (§2014:8.5.1.9.2): "Two dynamic-length
      *> elementary items always match, regardless of their definitions."
      *> D1 is alphanumeric and D2 national. They start at one position,
      *> so the groups are compatible and may be moved, each to the other
      *> (§2023:14.9.25.3 SR9, §2014:14.9.24.2 SR9). The sending item is
      *> empty in each MOVE, so no characters of one class go to the other.
      *> Fails if the match asks for one category, class or usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1 PIC X(2) VALUE "ab".
           05  D1 PIC X DYNAMIC LENGTH.
           05  Z1 PIC X VALUE "z".
       01  G2.
           05  A2 PIC X(2) VALUE "--".
           05  D2 PIC N DYNAMIC LENGTH.
           05  Z2 PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "" TO D1
           MOVE N"pq" TO D2
           MOVE G1 TO G2
           DISPLAY "[" A2 "]"
           MOVE N"" TO D2
           MOVE "cd" TO A2
           MOVE "rs" TO D1
           MOVE G2 TO G1
           DISPLAY "[" A1 "]"
           STOP RUN.
