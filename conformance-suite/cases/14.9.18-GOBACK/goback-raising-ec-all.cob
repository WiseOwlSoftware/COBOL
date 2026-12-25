      *>--- conformance-case
      *> id: goback-raising-ec-all
      *> rules: [SR-14.9.18.3-2, 2014-SR-14.9.17.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: strong14-goback-exception-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR2 (§2014:14.9.17.2 SR2): "Exception-name-1
      *> shall be a level-3 exception-name as specified in 14.6.13.1,
      *> Exception conditions." EC-ALL is the exception-name of level
      *> 1. The 2002 GOBACK statement has no syntax rule on this.
      *> Fails if the names of level 2 alone are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBECALLM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK RAISING EXCEPTION"
           GOBACK.
       END PROGRAM GBECALLM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBECALLS.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
<<         GOBACK RAISING EXCEPTION EC-ALL.
       P2.
           GOBACK RAISING EXCEPTION EC-USER-ONE.
       END PROGRAM GBECALLS.
