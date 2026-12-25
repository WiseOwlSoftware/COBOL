      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-2
      *> rules: [2002-GR-14.8.45.3-2, 2014-GR-14.9.45.3-2,
      *>     GR-14.9.49.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.4 GR2, under ALL FORMATS: "During the execution of a
      *> USE procedure, if a statement raises an exception condition that
      *> would cause the execution of a USE procedure that had previously
      *> been activated and had not yet returned control to the activating
      *> entity, the EC-FLOW-USE exception condition is set to exist."
      *> Format 4: the RAISE statement in D1 would execute D1 again.
      *> Fails if the RAISE of an object enters the active procedure
      *> again, or sets no exception condition.
       >>TURN EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE G2C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EO G2C.
       D1-P.
           DISPLAY "D1 IN"
           RAISE E
           DISPLAY "D1 OUT".
       DF SECTION.
           USE AFTER EC EC-FLOW-USE.
       DF-P.
           DISPLAY "FLOW " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MM SECTION.
       M1.
           INVOKE G2C "NEW" RETURNING E
           RAISE E
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM G2EO.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS G2C.
