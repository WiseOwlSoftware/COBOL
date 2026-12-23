*>--- conformance-case
*> id: pb7724_raise_unchecked_nonfatal_warned
*> rules: [GR-14.9.29.4-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724RW.
      *> A RAISE of a nonfatal exception condition whose checking is not enabled raises
      *> nothing: "If checking is not enabled, execution continues as if the exception did not
      *> occur" (14.6.13.1.4; 2002 14.5.12.1.3 and 2014 14.6.12.1.3 "the exception condition is
      *> ignored").  WiseOwl COBOL warns of it, and the warning cites the rule of the edition
      *> in force (kb/Work PB7724).
       PROCEDURE DIVISION.
       MAIN.
           RAISE EXCEPTION EC-USER-A.
           DISPLAY "CONTINUED".
           STOP RUN.
