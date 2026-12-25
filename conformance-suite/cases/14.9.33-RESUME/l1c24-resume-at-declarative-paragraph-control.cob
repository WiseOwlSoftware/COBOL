      *>--- conformance-case
      *> id: l1c24-resume-at-declarative-paragraph-control
      *> rules: [SR-14.9.33.3-3, 2014-SR-14.9.31.2-3,
      *>    2002-SR-14.8.31.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c24-resume-at-declarative-paragraph:
      *> the same program with the violation removed.
       >>TURN EC-USER-RZ CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24D-C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
       HZ-P.
           RESUME NEXT STATEMENT.
       HZ-Q.
           DISPLAY "HZ-Q".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-RZ.
           DISPLAY "DONE".
           STOP RUN.
