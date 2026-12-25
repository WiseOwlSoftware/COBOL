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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GWM.
       PROCEDURE DIVISION.
           CALL "S14GWS"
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
