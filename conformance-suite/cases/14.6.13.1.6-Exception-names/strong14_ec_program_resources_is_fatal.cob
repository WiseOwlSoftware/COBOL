      *>--- conformance-case
      *> id: strong14_ec_program_resources_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.103, 2014-GR-14.6.12.1.5-T14.78,
      *>    2002-GR-14.5.12.1.5-T14.67]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6 Table 13 (§2014:14.6.12.1.5,
      *> §2002:14.5.12.1.5 Table 14): "EC-PROGRAM-RESOURCES | Fatal".
      *> The condition is raised by RAISE, for which resources a CALL
      *> needs, and when they are not available, is the implementor's
      *> (§2002:14.8.4.3 GR3c). The exception procedure completes
      *> normally, and the run unit ends abnormally there because the
      *> condition is fatal. A compiler that takes it for a nonfatal
      *> one prints AFTER THE RAISE.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PRFA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE THE RAISE"
           RAISE EXCEPTION EC-PROGRAM-RESOURCES
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
