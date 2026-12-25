      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-L2_1
      *> rules: [1985-SR-XVI.3.3.2-p2, 1985-SR-XVI.3.3.2-L2.1]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_3_2-L2_1-control
      *>---
      *> §1985:XVI.3.3.2: "A PERFORM statement that appears in an
      *> independent segment can have within its range, in addition to
      *> any declarative sections whose execution is caused within that
      *> range, only one of the following"
      *> The PERFORM statement of the independent segment 60 has in its
      *> range A-SEC of segment 10 and B-SEC of segment 70; in the
      *> control B-SEC has segment 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF3.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-1.
       A-SEC SECTION 10.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 70.
       B-1.
           DISPLAY "B".
       PRF-SEC SECTION 60.
       P-1.
<<         PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
