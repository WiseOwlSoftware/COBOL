      *>--- conformance-case
      *> id: condition-name-subscript-before-qualifier-85
      *> rules: [1985-SR-IV.4.3.8.6-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: condition-name-subscript-before-qualifier-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.6: "The format and restrictions on the combined
      *> use of qualification and subscripting of condition-names is
      *> exactly that of 'identifier' except that data-name-1 is
      *> replaced by condition-name-1." That format
      *> (§1985:IV.4.3.8.5.2) has the subscripts after the last
      *> qualifier, so V-ON (2) OF G is no reference to a
      *> condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSUBQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  V PIC X OCCURS 3 TIMES.
               88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "NYN" TO G.
<<         IF V-ON (2) OF G
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
