      *>--- conformance-case
      *> id: condition-name-subscript-before-qualifier-85-control
      *> rules: [1985-SR-IV.4.3.8.6-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of condition-name-subscript-before-qualifier-85:
      *> the subscript follows the qualifier (§1985:IV.4.3.8.5.2), and
      *> V (2) is "Y".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSUBQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  V PIC X OCCURS 3 TIMES.
               88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "NYN" TO G.
           IF V-ON OF G (2)
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
