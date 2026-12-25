      *>--- conformance-case
      *> id: strong14_ec_i_o_linage_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.55, 2014-GR-14.6.12.1.5-T14.41,
      *>    2002-GR-14.5.12.1.5-T14.31]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6 Table 13 (§2014:14.6.12.1.5,
      *> §2002:14.5.12.1.5 Table 14): "EC-I-O-LINAGE | Fatal". The
      *> condition is raised by RAISE, so no I-O status takes part. The
      *> exception procedure completes normally, and the run unit ends
      *> abnormally there because the condition is fatal. A compiler
      *> that takes it for a nonfatal one prints AFTER THE RAISE.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LGFA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE THE RAISE"
           RAISE EXCEPTION EC-I-O-LINAGE
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
