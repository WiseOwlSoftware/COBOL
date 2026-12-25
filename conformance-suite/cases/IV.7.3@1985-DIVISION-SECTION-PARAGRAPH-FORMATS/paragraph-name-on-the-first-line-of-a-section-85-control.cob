      *>--- conformance-case
      *> id: paragraph-name-on-the-first-line-of-a-section-85-control
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of paragraph-name-on-the-first-line-of-a-section-85:
      *> P1 starts in area A of the line after the section header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARSECL-C.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "X".
       S1 SECTION.
       P1.
           DISPLAY "Y".
           STOP RUN.
