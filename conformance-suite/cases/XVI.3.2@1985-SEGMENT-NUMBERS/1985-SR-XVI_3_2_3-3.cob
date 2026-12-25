      *>--- conformance-case
      *> id: 1985-SR-XVI_3_2_3-3
      *> rules: [1985-SR-XVI.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_2_3-1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.2.3 SR3: "Sections in the declaratives must contain
      *> segment-numbers less than 50." The marked header of the section
      *> in the declaratives writes 50, which a section elsewhere may
      *> have; its control writes 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNUM3.
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     DEC-SEC SECTION 50.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DEC-1.
           DISPLAY "DECLARATIVE NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "FIRST SECTION".
           GO TO L-1.
       LAST-SEC SECTION 99.
       L-1.
           DISPLAY "LAST SECTION".
           STOP RUN.
