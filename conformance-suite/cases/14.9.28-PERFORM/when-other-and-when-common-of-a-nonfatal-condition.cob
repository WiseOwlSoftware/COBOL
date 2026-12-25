      *>--- conformance-case
      *> id: when-other-and-when-common-of-a-nonfatal-condition
      *> rules: [GR-14.9.28.4-18, GR-14.9.28.4-19, GR-14.9.28.4-20]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR18: for a condition that no WHEN phrase names
      *> "and there is a WHEN OTHER phrase, imperative-statement-3 is
      *> executed", and "if WHEN COMMON is specified", control is passed
      *> "to imperative-statement-4". GR19: after it "control is passed
      *> as indicated in General rule 20". GR20: "If the exception
      *> condition was nonfatal, execution continues with an implicit
      *> CONTINUE statement immediately following the statement in
      *> imperative-statement-1 in which the exception condition
      *> occurred."
      *> EC-USER-R7K is nonfatal and no WHEN phrase names it.
      *> The first PERFORM has no WHEN COMMON. GR18 has two sentences on
      *> where control goes then, the end of the PERFORM statement or
      *> General rule 20; the RAISE statement is the last of
      *> imperative-statement-1, so both give DONE-1 next.
      *> The second has WHEN COMMON: OTHER-2, COMMON-2, then AFTER-2, the
      *> statement after the RAISE statement.
      *> Fails if a phrase that names another condition runs, if COMMON-2
      *> comes before OTHER-2 or is missing, or if AFTER-2 is not
      *> displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KWO.
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-ALL CHECKING ON
           PERFORM
               DISPLAY "BODY-1"
               RAISE EXCEPTION EC-USER-R7K
           WHEN EC-BOUND-SUBSCRIPT
               DISPLAY "SPECIFIC-1"
           WHEN OTHER
               DISPLAY "OTHER-1"
           END-PERFORM.
           DISPLAY "DONE-1".
           PERFORM
               RAISE EXCEPTION EC-USER-R7K
               DISPLAY "AFTER-2"
           WHEN EC-BOUND-SUBSCRIPT
               DISPLAY "SPECIFIC-2"
           WHEN OTHER
               DISPLAY "OTHER-2"
           WHEN COMMON
               DISPLAY "COMMON-2"
           END-PERFORM.
           DISPLAY "DONE-2".
           STOP RUN.
