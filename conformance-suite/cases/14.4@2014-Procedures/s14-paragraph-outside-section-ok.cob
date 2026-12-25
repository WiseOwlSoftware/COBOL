      *>--- conformance-case
      *> id: s14-paragraph-outside-section-ok
      *> rules: [2002-SR-14.3-p1, 2014-SR-14.4-p1, SR-14.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-paragraph-outside-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PSEC-C.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
