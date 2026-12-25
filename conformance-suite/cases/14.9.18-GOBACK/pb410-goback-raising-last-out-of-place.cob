      *>--- conformance-case
      *> id: pb410-goback-raising-last-out-of-place
      *> rules: [SR-14.9.18.3-5, 2014-SR-14.9.17.2-5]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: strong14-goback-last-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR5: "The LAST phrase may be specified only in
      *> a declarative procedure or WHEN phrase of a PERFORM
      *> statement." The marked statement is in neither.
      *> (§2014:14.9.17.2 SR5 names the declarative procedure alone.)
      *> The 2002 GOBACK statement has no syntax rule on this, only
      *> general rules that work through the EXIT statement, so no flag
      *> is demanded at 2002. Fails if the marked line is accepted in
      *> silence.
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
<<         GOBACK RAISING LAST EXCEPTION.
       END PROGRAM S14GAS.
