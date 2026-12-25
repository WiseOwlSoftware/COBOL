      *>--- conformance-case
      *> id: strong14-goback-last-in-when
      *> rules: [SR-14.9.18.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR5: "The LAST phrase may be specified only in
      *> a declarative procedure or WHEN phrase of a PERFORM
      *> statement." The LAST phrase is in a WHEN phrase of a PERFORM
      *> statement. The GOBACK returns to the caller, so the line after
      *> the PERFORM statement is not reached. Fails if the statement
      *> is refused or does not return.
      *> S14GWO has it in the WHEN OTHER phrase and S14GWC in the WHEN
      *> COMMON phrase, which are WHEN phrases of the statement as
      *> well (§2023:14.9.28.2, format 3). WHEN OTHER needs checking
      *> to be on (§2023:14.9.28.4 GR14). Fails if the LAST phrase is
      *> allowed in a WHEN phrase with an exception-name only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GWM.
       PROCEDURE DIVISION.
           CALL "S14GWS"
           DISPLAY "BACK"
           CALL "S14GWO"
           DISPLAY "BACK"
           CALL "S14GWC"
           DISPLAY "BACK"
           GOBACK.
       END PROGRAM S14GWM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GWS.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           PERFORM
               RAISE EXCEPTION EC-USER-ONE
           WHEN EC-USER-ONE
               DISPLAY "IN WHEN"
               GOBACK RAISING LAST EXCEPTION
           END-PERFORM
           DISPLAY "NOT REACHED".
       END PROGRAM S14GWS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GWO.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
       >>TURN EC-USER-ONE CHECKING ON
           PERFORM
               RAISE EXCEPTION EC-USER-ONE
           WHEN EC-USER-TWO
               DISPLAY "WRONG WHEN"
           WHEN OTHER EXCEPTION
               DISPLAY "IN OTHER"
               GOBACK RAISING LAST EXCEPTION
           END-PERFORM
       >>TURN EC-USER-ONE CHECKING OFF
           DISPLAY "NOT REACHED".
       END PROGRAM S14GWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GWC.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
       P1.
           PERFORM
               RAISE EXCEPTION EC-USER-ONE
           WHEN EC-USER-ONE
               DISPLAY "WHEN FIRST"
           WHEN COMMON EXCEPTION
               DISPLAY "IN COMMON"
               GOBACK RAISING LAST EXCEPTION
           END-PERFORM
           DISPLAY "NOT REACHED".
       END PROGRAM S14GWC.
