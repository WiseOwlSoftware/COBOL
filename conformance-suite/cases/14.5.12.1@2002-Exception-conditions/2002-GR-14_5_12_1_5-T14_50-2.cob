      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_50-2
      *> rules: [2002-GR-14.5.12.1.5-T14.50, 2014-GR-14.6.12.1.5-T14.61]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 50: EC-OO-RESOURCE is Fatal.
      *> RAISE of the name runs the declarative; a fatal condition
      *> then ends the run unit, so AFTER is not displayed.
       >>TURN EC-OO-RESOURCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOORAIS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-RES SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-RESOURCE.
       OO-RES-PARA.
           DISPLAY "RESOURCE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-OO-RESOURCE
           DISPLAY "AFTER"
           STOP RUN.
