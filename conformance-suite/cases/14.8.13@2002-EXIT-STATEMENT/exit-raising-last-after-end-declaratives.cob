      *>--- conformance-case
      *> id: exit-raising-last-after-end-declaratives
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6,
      *>    SR-14.9.14.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-last-after-end-declaratives-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.2 SR6 (§2014:14.9.13.2 SR6): "The LAST phrase
      *> may be specified only in a declarative procedure."
      *> (§2023:14.9.14.3 SR6 adds the WHEN phrase of a PERFORM
      *> statement.) The program has declaratives, and an EXIT
      *> statement in them has the phrase; the marked statement stands
      *> after END DECLARATIVES, in no declarative procedure. Fails if
      *> a source element that has declaratives accepts LAST
      *> everywhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7EXAD.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M-S SECTION.
       MAIN.
           DISPLAY "X".
<<         EXIT PROGRAM RAISING LAST EXCEPTION.
           STOP RUN.
       END PROGRAM G7EXAD.
