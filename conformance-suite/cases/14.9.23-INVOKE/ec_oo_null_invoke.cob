*>--- conformance-case
*> id: ec_oo_null_invoke
*> rules: [GR-14.9.23.4-5, 2014-GR-14.9.22.3-5, GR-14.6.13.1.6-T13.85,
*>    2014-GR-14.6.12.1.5-T14.60]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> ISO §2023:14.9.23.4 GR5: "If identifier-1 is null, the EC-OO-NULL exception condition is set to exist and
      *> execution of the INVOKE statement is terminated." Table 13: Fatal, so the USE declarative runs and
      *> RESUME AT NEXT STATEMENT (§2023:14.9.33) keeps the run unit alive past the terminated INVOKE.
      *>
      *> O is an object reference that is never given an instance, so INVOKE O "PING" invokes on null. Before
      *> this fix the runtime threw uncaught: no statement guard was emitted around an INVOKE, so the
      *> declarative could not select and the run unit died with the condition unhandled.
      *>
      *> U is a universal object reference, null too: the same condition is set, and not EC-OO-METHOD, which a search for
      *> the method in no object would give.
      *>
      *> The condition is raised only because checking for it is enabled here (§2023:14.6.13.1.1); with checking
      *> off no condition is raised and the run unit ends (kb/Work PB6353, golden
      *> pb6353_unchecked_oo_null_raises_no_condition).
      >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOONULL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPING.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE O "PING".
           DISPLAY "AFTER".
           INVOKE U "PING".
           DISPLAY "AFTER-U".
           STOP RUN.
       END PROGRAM ECOONULL.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPING.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS CPING.
