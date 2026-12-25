      *>--- conformance-case
      *> id: r85-perform-range-of-two-independent-segments-control
      *> rules: [1985-GR-VI.6.21.4-15]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of r85-perform-range-of-two-independent-segments:
      *> the range lies in the segment 60 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PF15C.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM I1.
           STOP RUN.
       I1 SECTION 60.
       I1-P.
           DISPLAY "I1".
       I2 SECTION 70.
       I2-P.
           DISPLAY "I2".
