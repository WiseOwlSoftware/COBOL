      *>--- conformance-case
      *> id: r85-perform-into-another-independent-segment
      *> rules: [1985-GR-VI.6.21.4-16]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-perform-into-another-independent-segment-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR16: "A PERFORM statement that appears in an
      *> independent segment can have within its range, in addition to
      *> any declarative sections whose execution is caused within that
      *> range, only one of the following": sections and paragraphs
      *> "wholly contained in one or more non-independent segments", or
      *> "wholly contained in the same independent segment as that
      *> PERFORM statement".
      *> The PERFORM statement appears in the independent segment 60
      *> and its range lies in the independent segment 70.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PF16.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO I1.
       F1 SECTION 10.
       F1-P.
           DISPLAY "F1".
       I1 SECTION 60.
       I1-P.
<<         PERFORM I2.
           STOP RUN.
       I2 SECTION 70.
       I2-P.
           DISPLAY "I2".
