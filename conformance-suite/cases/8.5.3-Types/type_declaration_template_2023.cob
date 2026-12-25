      *>--- conformance-case
      *> id: type_declaration_template_2023
      *> rules: [GR-8.5.3.1-p1, 2002-GR-8.5.3-p1, 2014-GR-8.5.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: "A type is a template that contains all the
      *> characteristics of a data item and its subordinates." The
      *> typed item G has the three subordinates of T-REC, at their
      *> positions: a number with a leading separate sign, a
      *> right-justified item and an item that is blank when zero.
      *> Fails if a subordinate of the type or one of its clauses SIGN,
      *> JUSTIFIED, PICTURE or BLANK WHEN ZERO is not in G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEAKTYPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC TYPEDEF.
           05  T-N PIC S9(3) SIGN LEADING SEPARATE.
           05  T-J PIC X(4) JUSTIFIED RIGHT.
           05  T-Z PIC Z9 BLANK WHEN ZERO.
       01  G TYPE T-REC.
       01  E PIC -(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "-012" TO G
           IF T-N OF G IS NUMERIC
               DISPLAY "LEADING"
               MOVE T-N OF G TO E
               DISPLAY E
           ELSE
               DISPLAY "NOT LEADING"
           END-IF
           MOVE "012-" TO G
           IF T-N OF G IS NUMERIC
               DISPLAY "TRAILING"
           ELSE
               DISPLAY "NOT TRAILING"
           END-IF
           MOVE "AB" TO T-J OF G
           MOVE 7 TO T-Z OF G
           DISPLAY "[" G (5:6) "]"
           MOVE 0 TO T-Z OF G
           DISPLAY "[" G (5:6) "]"
           STOP RUN.
