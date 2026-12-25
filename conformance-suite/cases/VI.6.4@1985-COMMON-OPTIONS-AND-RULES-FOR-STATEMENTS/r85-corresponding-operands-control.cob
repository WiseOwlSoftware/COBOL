      *>--- conformance-case
      *> id: r85-corresponding-operands-control
      *> rules: [1985-GR-VI.6.4.3-3, 1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-corresponding-into-a-level-77-item,
      *> r85-corresponding-of-a-condition-name and
      *> r85-corresponding-into-a-reference-modified-group: D1 and D2
      *> are the groups G1 and G2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CORC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W PIC X(2) VALUE "ZZ".
       01  G1.
           05  A PIC X VALUE "P".
               88  C VALUE "P".
           05  B PIC X VALUE "S".
       01  G2.
           05  A PIC X VALUE "R".
           05  B PIC X VALUE "T".
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY G2 W.
           STOP RUN.
