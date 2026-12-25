      *>--- conformance-case
      *> id: s14-content-argument-superclass
      *> rules: [2002-SR-14.7.1.2.2-p2, 2014-SR-14.8.1.2.2-p2,
      *>    SR-14.8.2.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-content-argument-superclass-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3: for an object-reference formal the rules are
      *> those of a SET from the argument. A reference of a superclass is
      *> no sender of a SET into one of its subclass.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14CARB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S14CARB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14CARD INHERITS FROM S14CARB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14CARB.
       END CLASS S14CARD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAOB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14CARB
           CLASS S14CARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE S14CARB.
       01 B USAGE OBJECT REFERENCE S14CARD.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14CAOBS" AS NESTED USING BY CONTENT A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAOBS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE S14CARD.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14CAOBS.
       END PROGRAM S14CAOB.
