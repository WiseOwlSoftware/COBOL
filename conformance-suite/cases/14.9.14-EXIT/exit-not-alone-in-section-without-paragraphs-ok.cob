      *>--- conformance-case
      *> id: exit-not-alone-in-section-without-paragraphs-ok
      *> rules: [SR-14.9.14.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of exit-not-alone-in-section-without-paragraphs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNSWP-C.
       PROCEDURE DIVISION.
       S1 SECTION.
       M1.
           PERFORM S2.
           DISPLAY "DONE".
           STOP RUN.
       S2 SECTION.
           EXIT.
