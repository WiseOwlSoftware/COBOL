      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-2
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-2]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_3_2-2-control
      *>---
      *> §1985:XVI.3.3.2: "A PERFORM statement that appears in a section
      *> that is not in an independent segment can have within its
      *> range, in addition to any declarative sections whose execution
      *> is caused within that range, only one of the following"
      *> The PERFORM statement of segment 10 has two independent
      *> segments in its range, 60 and 70; in the control both sections
      *> have segment 60.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPF2.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-1.
       A-SEC SECTION 60.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 70.
       B-1.
           DISPLAY "B".
       PRF-SEC SECTION 10.
       P-1.
<<         PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
