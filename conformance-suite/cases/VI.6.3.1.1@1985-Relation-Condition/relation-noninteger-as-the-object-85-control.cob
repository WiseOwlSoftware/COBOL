      *>--- conformance-case
      *> id: relation-noninteger-as-the-object-85-control
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of relation-noninteger-item-as-the-object-85 and of
      *> relation-noninteger-literal-as-the-object-85: the object is an
      *> integer item, then an integer literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNIOBJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  X PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
           IF X = I DISPLAY "T" ELSE DISPLAY "F".
           IF X = 15 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
