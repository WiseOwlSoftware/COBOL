      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_6-p3-control
      *> rules: [1985-SR-IV.4.3.8.6-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_3_8_6-p3: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05CNOS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  V       PIC X OCCURS 3 TIMES.
               88  V-ON  VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "N" TO G1.
           MOVE "Y" TO V (2).
           IF V-ON (2)
               DISPLAY "ON".
           STOP RUN.
