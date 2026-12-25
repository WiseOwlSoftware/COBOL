      *>--- conformance-case
      *> id: pb409-goback-in-global-declarative
      *> rules: [SR-14.9.18.3-1, 2014-SR-14.9.17.2-1,
      *>    2002-SR-14.8.17.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-goback-declarative-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR1: "The GOBACK statement shall not be
      *> specified in a declarative procedure for which the GLOBAL
      *> phrase is specified in the associated USE statement."
      *> (§2014:14.9.17.2 SR1 and §2002:14.8.17.2 SR1 likewise.) The
      *> marked GOBACK is in the declarative procedure whose USE
      *> statement has the GLOBAL phrase. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GLM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK IN DECLARATIVES"
           GOBACK.
       END PROGRAM S14GLM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       G1-P.
<<         GOBACK.
       L1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       L1-P.
           GOBACK.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           GOBACK.
       END PROGRAM S14GLS.
