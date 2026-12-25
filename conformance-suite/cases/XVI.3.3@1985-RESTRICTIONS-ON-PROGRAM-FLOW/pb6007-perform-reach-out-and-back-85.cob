      *>--- conformance-case
      *> id: pb6007-perform-reach-out-and-back-85
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-1]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb6007-perform-reach-out-and-back-85-control
      *>---
      *> §1985:XVI.3.3.2: "A PERFORM statement that appears in a section
      *> that is not in an independent segment can have within its
      *> range, in addition to any declarative sections whose execution
      *> is caused within that range, only one of the following"
      *> The range named is O30 (segment 30) and O60 (segment 60). O30-1
      *> goes out to O20-1, which comes back to O30-X, and O30-X falls
      *> into O60: both segments are in the range. In the control O60
      *> has segment 40.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6007PR.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO MRG-1.
       MRG-SEC SECTION 10.
       MRG-1.
<<         PERFORM O30 THRU O60.
           DISPLAY "DONE".
           STOP RUN.
       O20 SECTION 20.
       O20-1.
           DISPLAY "O20".
           GO TO O30-X.
       O30 SECTION 30.
       O30-1.
           GO TO O20-1.
       O30-X.
           DISPLAY "O30-X".
       O60 SECTION 60.
       O60-1.
           DISPLAY "O60".
