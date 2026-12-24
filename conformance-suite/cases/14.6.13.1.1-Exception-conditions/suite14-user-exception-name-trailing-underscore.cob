      *>--- conformance-case
      *> id: suite14-user-exception-name-trailing-underscore
      *> rules: [SR-14.6.13.1.1-p8, 2014-SR-14.6.12.1-p7,
      *>    2002-SR-14.5.12.1-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_user_exception_name_with_underscore
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p7: "The hyphen or underscore shall not appear
      *> as the last character of the suffix."
      *> The user-defined exception-name of the RAISE statement ends in
      *> an underscore; the declarative names EC-USER only, so the name
      *> of the RAISE statement is the one violation.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WP6MC49.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-USER.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "D " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
<<         RAISE EXCEPTION EC-USER-ABC_
           DISPLAY "NEXT"
           STOP RUN.
