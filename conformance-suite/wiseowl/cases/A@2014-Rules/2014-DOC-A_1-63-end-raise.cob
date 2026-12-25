      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-raise
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on is the implementor's. docs/conformance section 3,
      *> D-FATAL-UNCHECKED: a RAISE statement that names a fatal
      *> exception-name whose checking is not enabled ends the run
      *> unit. Neither the rest of the raising program nor that of its
      *> activator is executed. That no declarative of the activator
      *> runs is pb6298_raise_fatal_unchecked_raises_no_condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163Z.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "D14A163ZS"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM D14A163Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163ZS.
       PROCEDURE DIVISION.
       SUB-P.
           RAISE EXCEPTION EC-BOUND-REF-MOD
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM D14A163ZS.
