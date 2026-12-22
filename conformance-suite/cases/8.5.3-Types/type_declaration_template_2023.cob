      *>--- conformance-case
      *> id: type_declaration_template_2023
      *> rules: [GR-8.5.3.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.1: a type declaration is a template holding the
      *> characteristics of an item and its subordinates, referenced by
      *> TYPE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEAKTYPX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC S9(3) SIGN LEADING SEPARATE.
       01  G.
           05  N TYPE T-NUM.
       01  E PIC -(3)9.
       PROCEDURE DIVISION.
           MOVE "-012" TO G
           IF N IS NUMERIC
               DISPLAY "LEADING"
               MOVE N TO E
               DISPLAY E
           ELSE
               DISPLAY "NOT LEADING"
           END-IF
           MOVE "012-" TO G
           IF N IS NUMERIC
               DISPLAY "TRAILING"
           ELSE
               DISPLAY "NOT TRAILING"
           END-IF
           STOP RUN.
