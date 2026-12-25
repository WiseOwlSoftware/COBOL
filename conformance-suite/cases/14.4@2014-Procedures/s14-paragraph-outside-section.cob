      *>--- conformance-case
      *> id: s14-paragraph-outside-section
      *> rules: [2002-SR-14.3-p1, 2014-SR-14.4-p1, SR-14.4.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-paragraph-outside-section-ok
      *> source-format: fixed
      *>---
      *> §2023:14.4.1: if one paragraph is in a section, all are. P0 is in
      *> none. The general format (14.2.1) says the same, so no program
      *> breaks one without the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PSEC.
       PROCEDURE DIVISION.
<<     P0.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
