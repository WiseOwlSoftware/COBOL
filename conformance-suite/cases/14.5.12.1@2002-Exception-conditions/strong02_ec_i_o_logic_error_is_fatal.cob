      *>--- conformance-case
      *> id: strong02_ec_i_o_logic_error_is_fatal
      *> rules: [2002-GR-14.5.12.1.5-T14.32, 2014-GR-14.6.12.1.5-T14.42]
      *> accept: [2002, 2014]
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 and §2014:14.6.12.1.5 Table 14:
      *> "EC-I-O-LOGIC-ERROR | Fatal | I-O status "4x"". The condition
      *> is raised by RAISE, so no I-O status takes part, after which
      *> an implementor may let the run unit go on. The exception
      *> procedure completes normally, and the run unit ends abnormally
      *> there because the condition is fatal. A compiler that takes it
      *> for a nonfatal one prints AFTER THE RAISE.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       PROGRAM-ID. S02LEFA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       D-1-P.
           DISPLAY "CONDITION "
               FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE THE RAISE"
           RAISE EXCEPTION EC-I-O-LOGIC-ERROR
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
