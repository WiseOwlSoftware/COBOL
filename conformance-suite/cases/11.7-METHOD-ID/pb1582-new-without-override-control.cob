*>--- conformance-case
*> id: pb1582-new-without-override-control
*> rules: [2014-SR-11.7.2-4, SR-11.7.3-4, GR-14.8.3.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1582-new-without-override:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1582WK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           INVOKE SUPER "NEW" RETURNING LK.
       END METHOD NEW.
       END FACTORY.
       END CLASS PB1582WK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1582WMK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB1582WMK.
