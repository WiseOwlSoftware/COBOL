      *>--- conformance-case
      *> id: strong02_ec_i_o_permanent_error_is_fatal
      *> rules: [2002-GR-14.5.12.1.5-T14.33, 2014-GR-14.6.12.1.5-T14.43]
      *> accept: [2002, 2014]
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 and §2014:14.6.12.1.5 Table 14:
      *> "EC-I-O-PERMANENT-ERROR | Fatal | I-O status "3x"". The
      *> condition is raised by RAISE, so no I-O status takes part,
      *> after which an implementor may let the run unit go on. The
      *> exception procedure completes normally, and the run unit ends
      *> abnormally there because the condition is fatal. A compiler
      *> that takes it for a nonfatal one prints AFTER THE RAISE.
       >>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
       PROGRAM-ID. S02PEFA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D-1-P.
           DISPLAY "CONDITION "
               FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE THE RAISE"
           RAISE EXCEPTION EC-I-O-PERMANENT-ERROR
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
