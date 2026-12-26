      *>--- conformance-case
      *> id: r85-perform-range-over-a-fixed-and-its-own-segment
      *> rules: [1985-GR-VI.6.21.4-16, 1985-SR-XVI.3.3.2-L2.2,
      *>    1985-SR-XVI.3.3.2-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the segment-numbers stand in the source text"}
      *> control: 1985-SR-XVI_3_3_2-L2_1-control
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
      *> The PERFORM statement of the independent segment 60 has in its
      *> range A-SEC of segment 10 and B-SEC of its own segment 60: each
      *> alone is allowed, both together are not. In the control B-SEC
      *> has segment 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF16.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-1.
       A-SEC SECTION 10.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 60.
       B-1.
           DISPLAY "B".
       PRF-SEC SECTION 60.
       P-1.
<<         PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
