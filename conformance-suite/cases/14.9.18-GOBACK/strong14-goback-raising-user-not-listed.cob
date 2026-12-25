      *>--- conformance-case
      *> id: strong14-goback-raising-user-not-listed
      *> rules: [SR-14.9.18.3-2, 2014-SR-14.9.17.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: strong14-goback-exception-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR2: "Exception-name-1 shall be a level-3
      *> exception-name as specified in 14.6.13.1, Exception
      *> conditions. If exception-name-1 is a level-3 exception-name
      *> for EC-USER, exception-name-1 shall be specified in the
      *> RAISING phrase of the procedure division header of the source
      *> element in which this GOBACK statement is contained."
      *> EC-USER-TWO is a level-3 EC-USER name that the header does not
      *> specify. The 2002 GOBACK statement has no syntax rule on this,
      *> only general rules that work through the EXIT statement, so no
      *> flag is demanded at 2002. Fails if the marked line is accepted
      *> in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GXM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK RAISING EXCEPTION"
           GOBACK.
       END PROGRAM S14GXM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GXS.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
       P2.
<<         GOBACK RAISING EXCEPTION EC-USER-TWO.
       END PROGRAM S14GXS.
