      *>--- conformance-case
      *> id: segment-50-in-the-second-declarative-section
      *> rules: [1985-SR-XVI.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: segment-50-in-the-second-declarative-section-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.2.3 SR3: "Sections in the declaratives must
      *> contain segment-numbers less than 50."
      *> The first section of the declaratives has the segment-number
      *> 49 and complies; the second has 50. No file is opened, so no
      *> declarative procedure is executed. Fails if only the first
      *> section after DECLARATIVES is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022F.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1-P.
           DISPLAY "DECLARATIVE 1 NOT TAKEN".
<<     D2-SEC SECTION 50.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D2-P.
           DISPLAY "DECLARATIVE 2 NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
