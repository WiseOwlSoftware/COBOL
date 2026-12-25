      *>--- conformance-case
      *> id: r85-perform-into-another-independent-segment-control
      *> rules: [1985-GR-VI.6.21.4-16]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of r85-perform-into-another-independent-segment:
      *> the range lies in a non-independent segment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PF16C.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO I1.
       F1 SECTION 10.
       F1-P.
           DISPLAY "F1".
       I1 SECTION 60.
       I1-P.
           PERFORM F1.
           STOP RUN.
       I2 SECTION 70.
       I2-P.
           DISPLAY "I2".
