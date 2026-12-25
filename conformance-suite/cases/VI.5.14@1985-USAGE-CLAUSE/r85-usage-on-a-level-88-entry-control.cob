      *>--- conformance-case
      *> id: r85-usage-on-a-level-88-entry-control
      *> rules: [1985-SR-VI.5.14.3-1, 1985-GR-VI.5.15.5-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-usage-on-a-level-88-entry: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C22C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
           88  C VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
