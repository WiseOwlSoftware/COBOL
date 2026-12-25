      *>--- conformance-case
      *> id: r85-value-in-the-linkage-section-control
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-value-in-the-linkage-section: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VLNKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           CALL "P85VLNS" USING W.
           STOP RUN.
       END PROGRAM P85VLNKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VLNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "GOT " L.
           EXIT PROGRAM.
       END PROGRAM P85VLNS.
