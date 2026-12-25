      *>--- conformance-case
      *> id: condition-name-with-fewer-subscripts-than-its-variable-85-control
      *> rules: [1985-SR-IV.4.3.8.6-p3, 1985-SR-IV.4.3.8.6-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> condition-name-with-fewer-subscripts-than-its-variable-85: the
      *> reference has both subscripts, and V (2, 3) is "Y".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  R OCCURS 2 TIMES.
               10  V PIC X OCCURS 3 TIMES.
                   88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "N" TO G.
           MOVE "Y" TO V (2, 3).
           IF V-ON OF R (2, 3)
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
