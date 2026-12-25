      *>--- conformance-case
      *> id: strong14-goback-last-legal
      *> rules: [SR-14.9.18.3-5, 2014-SR-14.9.17.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR5: "The LAST phrase may be specified only in
      *> a declarative procedure or WHEN phrase of a PERFORM
      *> statement." (§2014:14.9.17.2 SR5: "only in a declarative
      *> procedure".) The LAST phrase is in a declarative procedure.
      *> The control of the flagged test. Fails if it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GAM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK RAISING LAST"
           GOBACK.
       END PROGRAM S14GAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GAS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CONTINUE.
       END PROGRAM S14GAS.
