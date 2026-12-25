      *>--- conformance-case
      *> id: condition-name-with-too-many-subscripts-85
      *> rules: [1985-SR-IV.4.3.8.6-p3, 1985-SR-IV.4.3.8.6-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: condition-name-with-too-many-subscripts-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.6: "If references to a conditional variable
      *> require subscripting, reference to any of its condition-names
      *> also requires the same combination of subscripting." V is an
      *> item of a table of one dimension; the reference to its
      *> condition-name V-ON has two subscripts, and the first alone
      *> would be right. A compiler that diagnoses too few subscripts
      *> and ignores one too many accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609CNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  V PIC X OCCURS 3 TIMES.
               88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "NYN" TO G.
<<         IF V-ON (2, 1)
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
