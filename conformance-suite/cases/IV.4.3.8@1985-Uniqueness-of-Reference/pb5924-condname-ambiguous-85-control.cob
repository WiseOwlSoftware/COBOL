      *>--- conformance-case
      *> id: pb5924-condname-ambiguous-85-control
      *> rules: [1985-SR-IV.4.3.8.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-condname-ambiguous-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNAMB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  V1  PIC 9 VALUE 1.
               88  IS-ON  VALUE 1.
       01  REC-B.
           05  V2  PIC 9 VALUE 0.
               88  IS-ON  VALUE 1.
       01  TAB.
           05  E  PIC 9 OCCURS 3 TIMES.
               88  E-ON  VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF IS-ON OF REC-A DISPLAY "ON".
           STOP RUN.
