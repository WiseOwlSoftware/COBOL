      *>--- conformance-case
      *> id: suite14_locale_exception_names
      *> rules: [2014-DOC-A.4.8-1]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> The exception-names EC-LOCALE and EC-ORDER-NOT-SUPPORTED in the
      *> TURN directive, the USE statement, the RAISE statement and the
      *> RAISING phrase of GOBACK (§2014:A.4.8 item 1). No locale-name
      *> and no ordering-name is written, because the implementor
      *> specifies the literals allowed for them.
      *> RAISE names a level-3 name, which the declarative of the level-2
      *> name EC-LOCALE handles. The called program returns with
      *> EC-LOCALE-INVALID, and the declarative of the caller runs again.
       >>TURN EC-LOCALE EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEXN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-LOCALE SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE.
       D-L.
           DISPLAY "LOCALE " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D-ORDER SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       D-O.
           DISPLAY "ORDER " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-LOCALE-MISSING.
           RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED.
           CALL "S14LEXR".
           DISPLAY "END".
           STOP RUN.
       END PROGRAM S14LEXN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEXR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CALLED".
           GOBACK RAISING EXCEPTION EC-LOCALE-INVALID.
       END PROGRAM S14LEXR.
