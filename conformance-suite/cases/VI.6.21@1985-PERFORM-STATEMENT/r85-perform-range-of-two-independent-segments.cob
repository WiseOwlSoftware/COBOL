      *>--- conformance-case
      *> id: r85-perform-range-of-two-independent-segments
      *> rules: [1985-GR-VI.6.21.4-15]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-perform-range-of-two-independent-segments-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR15: "A PERFORM statement that appears in a
      *> section that is not in an independent segment can have within
      *> its range, in addition to any declarative sections whose
      *> execution is caused within that range only one of the
      *> following": sections and paragraphs "wholly contained in one
      *> or more non-independent segments", or "wholly contained in a
      *> single independent segment".
      *> The range I1 THRU I2 lies in the independent segments 60 and
      *> 70.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PF15.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         PERFORM I1 THRU I2.
           STOP RUN.
       I1 SECTION 60.
       I1-P.
           DISPLAY "I1".
       I2 SECTION 70.
       I2-P.
           DISPLAY "I2".
