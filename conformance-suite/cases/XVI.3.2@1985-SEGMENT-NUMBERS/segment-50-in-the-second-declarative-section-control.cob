      *>--- conformance-case
      *> id: segment-50-in-the-second-declarative-section-control
      *> rules: [1985-SR-XVI.3.2.3-3]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of segment-50-in-the-second-declarative-section:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022FC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1-P.
           DISPLAY "DECLARATIVE 1 NOT TAKEN".
       D2-SEC SECTION 48.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D2-P.
           DISPLAY "DECLARATIVE 2 NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
