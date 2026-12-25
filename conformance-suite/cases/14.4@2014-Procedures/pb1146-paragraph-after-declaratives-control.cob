      *>--- conformance-case
      *> id: pb1146-paragraph-after-declaratives-control
      *> rules: [2002-SR-14.3-p1, 2014-SR-14.4-p1, SR-14.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.4.1 (§2014:14.4 and §2002:14.3 likewise): "If one
      *> paragraph is in a section, all paragraphs shall be in
      *> sections."
      *> The control of pb1146-paragraph-after-declaratives: P1 is in a
      *> section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       ERR-P.
           DISPLAY "IN THE DECLARATIVES".
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           DISPLAY "AFTER THE DECLARATIVES".
           STOP RUN.
