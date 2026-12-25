      *>--- conformance-case
      *> id: call-imperative-statement-that-branches-85
      *> rules: [1985-GR-X.5.2.4-2, 1985-GR-X.5.2.4-3,
      *>    2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR2: "If a procedure branching or conditional
      *> statement which causes explicit transfer of control is
      *> executed, control is transferred in accordance with the rules
      *> for that statement; otherwise, upon completion of the execution
      *> of imperative-statement-2, control is transferred to the end of
      *> the CALL statement."
      *> §1985:X.5.2.4 GR3a: "If a procedure branching or conditional
      *> statement which causes explicit transfer of control is
      *> executed, control is transferred in accordance with the rules
      *> for that statement; otherwise, upon completion of the execution
      *> of imperative-statement-1, control is transferred to the end of
      *> the CALL statement and the NOT ON EXCEPTION phrase, if
      *> specified, is ignored."
      *> CBRSUB is in the run unit, so the first CALL runs its NOT ON
      *> EXCEPTION phrase; no program CBRNONE exists, so the second runs
      *> its ON EXCEPTION phrase and the third its ON OVERFLOW phrase.
      *> Each phrase ends with GO TO, so none of the lines marked AFTER
      *> is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRMAIN.
       PROCEDURE DIVISION.
       P-0.
           CALL "CBRSUB"
               ON EXCEPTION DISPLAY "ABSENT 1"
               NOT ON EXCEPTION DISPLAY "CALLED 1" GO TO P-2
           END-CALL.
           DISPLAY "AFTER 1".
       P-1.
           DISPLAY "PASSED THROUGH P-1".
       P-2.
           CALL "CBRNONE"
               ON EXCEPTION DISPLAY "ABSENT 2" GO TO P-4
               NOT ON EXCEPTION DISPLAY "CALLED 2"
           END-CALL.
           DISPLAY "AFTER 2".
       P-3.
           DISPLAY "PASSED THROUGH P-3".
       P-4.
           CALL "CBRNONE"
               ON OVERFLOW DISPLAY "ABSENT 3" GO TO P-6
           END-CALL.
           DISPLAY "AFTER 3".
       P-5.
           DISPLAY "PASSED THROUGH P-5".
       P-6.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM CBRMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRSUB.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM CBRSUB.
