      *>--- conformance-case
      *> id: s14-content-argument-superclass-ok
      *> rules: [2002-SR-14.7.1.2.2-p2, 2014-SR-14.8.1.2.2-p2,
      *>    SR-14.8.2.3.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-content-argument-superclass:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14CARB-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S14CARB-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14CARD-C INHERITS FROM S14CARB-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14CARB-C.
       END CLASS S14CARD-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAOB-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14CARB-C
           CLASS S14CARD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE S14CARB-C.
       01 B USAGE OBJECT REFERENCE S14CARD-C.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CAOBS-C" AS NESTED USING BY CONTENT B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAOBS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE S14CARD-C.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14CAOBS-C.
       END PROGRAM S14CAOB-C.
