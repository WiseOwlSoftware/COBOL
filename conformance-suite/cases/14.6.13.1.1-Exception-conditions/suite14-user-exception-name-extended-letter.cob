      *>--- conformance-case
      *> id: suite14-user-exception-name-extended-letter
      *> rules: [2014-SR-14.6.12.1-p7, 2002-SR-14.5.12.1-p7,
      *>    SR-14.6.13.1.1-p8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_user_exception_name_with_underscore
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p7: the suffix has "only characters selected
      *> from the set of basic letters, basic digits, and the hyphen
      *> and underscore basic special characters." The name of the
      *> RAISE statement has the letter É, an extended letter: a COBOL
      *> word may have it, the suffix of a user-defined exception-name
      *> may not. The declarative names EC-USER only, so the name is
      *> the one violation.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14UXL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
<<      RAISE EXCEPTION EC-USER-CAFÉ
           DISPLAY "NEXT"
           STOP RUN.
