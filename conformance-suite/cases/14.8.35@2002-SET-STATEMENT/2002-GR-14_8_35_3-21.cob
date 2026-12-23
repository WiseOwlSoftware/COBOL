      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-21
      *> rules: [2002-GR-14.8.35.3-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR21: "If the locale specified by
      *> locale-name-1 is not available, the EC-LOCALE-MISSING
      *> exception condition is set to exist." The LOCALE clause
      *> names a locale no system has. The declarative ends the run
      *> unit.
           >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE XX IS "xx-NOWHERE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "EC-LOCALE-MISSING RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "SET"
           SET LOCALE LC_TIME TO XX
           DISPLAY "SET ACCEPTED"
           STOP RUN.
