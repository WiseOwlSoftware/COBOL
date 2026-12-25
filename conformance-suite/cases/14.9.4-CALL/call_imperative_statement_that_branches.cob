      *>--- conformance-case
      *> id: call_imperative_statement_that_branches
      *> rules: [GR-14.9.4.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.4 GR3 h) 1.: "If control is returned from
      *> imperative-statement-1, control is then transferred to the end
      *> of the CALL statement." GR3 i): "If control is returned from
      *> imperative-statement-2, control is then transferred to the end
      *> of the CALL statement." Each phrase that is executed ends with
      *> GO TO, so control is not returned from it, and no line AFTER
      *> or PASSED is displayed. Fails if control goes to the end of
      *> the CALL statement. (The test of the earlier editions,
      *> call-imperative-statement-that-branches-85, has an ON OVERFLOW
      *> phrase, which 2023 lacks.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CISBM.
       PROCEDURE DIVISION.
       P-0.
           CALL "CISBS"
               ON EXCEPTION DISPLAY "ABSENT 1"
               NOT ON EXCEPTION DISPLAY "CALLED 1" GO TO P-2
           END-CALL.
           DISPLAY "AFTER 1".
       P-1.
           DISPLAY "PASSED THROUGH P-1".
       P-2.
           CALL "CISBNONE"
               ON EXCEPTION DISPLAY "ABSENT 2" GO TO P-4
               NOT ON EXCEPTION DISPLAY "CALLED 2"
           END-CALL.
           DISPLAY "AFTER 2".
       P-3.
           DISPLAY "PASSED THROUGH P-3".
       P-4.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM CISBM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CISBS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "SUB".
           GOBACK.
       END PROGRAM CISBS.
