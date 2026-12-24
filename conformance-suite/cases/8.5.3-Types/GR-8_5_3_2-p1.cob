      *>--- conformance-case
      *> id: GR-8_5_3_2-p1
      *> rules: [GR-8.5.3.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.2 (GR-8.5.3.2-p1): "Weakly-typed items have the
      *> characteristics of their corresponding type declarations.
      *> These characteristics cannot be overridden by specifications
      *> on ..."
      *> The type carries its SIGN clause: a type without it would
      *> read the minus as trailing or invalid.
      *> Fails if the typed item loses the SIGN clause of its type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEAKTYP-F2.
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
