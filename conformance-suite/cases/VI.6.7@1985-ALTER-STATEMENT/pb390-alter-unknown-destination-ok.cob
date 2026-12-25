      *>--- conformance-case
      *> id: pb390-alter-unknown-destination-ok
      *> rules: [1985-SR-VI.6.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb390-alter-unknown-destination: the same
      *> program with the violation removed. P1 goes to P3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB390ALTD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "W".
       PROCEDURE DIVISION.
       P0.
           ALTER P1 TO PROCEED TO P3.
       P1.
           GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
