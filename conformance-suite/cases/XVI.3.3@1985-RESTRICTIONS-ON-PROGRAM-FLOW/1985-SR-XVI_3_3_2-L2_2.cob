      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-L2_2
      *> rules: [1985-SR-XVI.3.3.2-p2, 1985-SR-XVI.3.3.2-L2.2]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_3_2-L2_2-control
      *>---
      *> §1985:XVI.3.3.2: "A PERFORM statement that appears in an
      *> independent segment can have within its range, in addition to
      *> any declarative sections whose execution is caused within that
      *> range, only one of the following"
      *> The PERFORM statement of the independent segment 60 has another
      *> independent segment, 70, in its range; in the control B-SEC has
      *> segment 60.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF4.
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
<<         PERFORM B-SEC.
           DISPLAY "DONE".
           STOP RUN.
