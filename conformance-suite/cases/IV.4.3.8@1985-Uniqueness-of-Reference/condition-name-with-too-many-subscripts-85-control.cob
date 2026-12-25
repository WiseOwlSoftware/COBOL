      *>--- conformance-case
      *> id: condition-name-with-too-many-subscripts-85-control
      *> rules: [1985-SR-IV.4.3.8.6-p3, 1985-SR-IV.4.3.8.6-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of condition-name-with-too-many-subscripts-85: the
      *> reference has the one subscript of V (§1985:IV.4.3.8.6), and V
      *> (2) is "Y".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609CNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  V PIC X OCCURS 3 TIMES.
               88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "NYN" TO G.
           IF V-ON (2)
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
