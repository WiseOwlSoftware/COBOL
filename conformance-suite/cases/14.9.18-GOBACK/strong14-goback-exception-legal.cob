      *>--- conformance-case
      *> id: strong14-goback-exception-legal
      *> rules: [SR-14.9.18.3-2, 2014-SR-14.9.17.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR2: "Exception-name-1 shall be a level-3
      *> exception-name as specified in 14.6.13.1, Exception
      *> conditions. If exception-name-1 is a level-3 exception-name
      *> for EC-USER, exception-name-1 shall be specified in the
      *> RAISING phrase of the procedure division header of the source
      *> element in which this GOBACK statement is contained."
      *> (§2014:14.9.17.2 SR2 likewise.) One GOBACK raises a level-3
      *> name that is not for EC-USER, one raises the level-3 EC-USER
      *> name that the header specifies. The control of the flagged
      *> tests. Fails if either statement is refused.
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
           GOBACK RAISING EXCEPTION EC-USER-ONE.
       END PROGRAM S14GXS.
