      *>--- conformance-case
      *> id: g2-exit-section-outside-section-ok
      *> rules: [2002-SR-14.8.13.2-11, 2014-SR-14.9.13.2-11,
      *>    SR-14.9.14.3-9, GR-14.9.14.4-7, 2002-GR-14.8.13.3-12,
      *>    2014-GR-14.9.13.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-exit-section-outside-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN11-C.
       PROCEDURE DIVISION.
       S1 SECTION.
       MAIN-P.
           DISPLAY "M".
           EXIT SECTION.
       S2 SECTION.
       P1.
           DISPLAY "P1" STOP RUN.
