      *>--- conformance-case
      *> id: sentence-directly-after-a-section-header-85
      *> rules: [1985-SR-IV.6.4.1.4.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: sentence-directly-after-a-section-header-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.1.4.2 p1: "The body of the Procedure Division
      *> must conform to one of the following formats". In format 1 the
      *> header of a section is followed by paragraphs alone, and a
      *> sentence stands only after a paragraph-name. The first DISPLAY
      *> sentence has none before it. The formats of the later editions
      *> allow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECLEAD.
       PROCEDURE DIVISION.
       S1 SECTION.
<<         DISPLAY "LEAD".
       P1.
           DISPLAY "P1".
           STOP RUN.
