      *>--- conformance-case
      *> id: suite14-user-exception-name-without-user
      *> rules: [SR-14.6.13.1.1-p8, 2014-SR-14.6.12.1-p7,
      *>    2002-SR-14.5.12.1-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_user_exception_name_with_underscore
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.1: "The level-3 exception-names for
      *> user-defined exceptions shall start with the characters
      *> 'EC-USER-'" (§2014:14.6.12.1, §2002:14.5.12.1 the same).
      *> EC-MINE-A1 does not, and no list of the standard has it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14UNWU.
       PROCEDURE DIVISION.
       MAIN-P.
<<         RAISE EXCEPTION EC-MINE-A1
           DISPLAY "NEXT"
           STOP RUN.
