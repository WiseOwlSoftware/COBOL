      *>--- conformance-case
      *> id: 1985-SR-XVI_3_2_3-1
      *> rules: [1985-SR-XVI.3.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_2_3-1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.2.3 SR1: "The segment-number must be an integer
      *> ranging in value from 0 through 99." The marked section header
      *> writes 100, the first value above the range; its control writes
      *> 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNUM1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEC-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DEC-1.
           DISPLAY "DECLARATIVE NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "FIRST SECTION".
           GO TO L-1.
<<     LAST-SEC SECTION 100.
       L-1.
           DISPLAY "LAST SECTION".
           STOP RUN.
