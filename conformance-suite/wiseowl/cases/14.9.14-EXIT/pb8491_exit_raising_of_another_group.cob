      *>--- conformance-case
      *> id: pb8491_exit_raising_of_another_group
      *> rules: [SR-14.9.14.3-5, SR-14.2.2-8, SR-14.2.2-9,
      *>    GR-14.6.13.1.5-L2.2, SR-12.3.8.3-6, SR-12.3.8.3-9]
      *> accept: [2002, 2014]
      *> files: [pb8491_exit_classes_lib.cbl,
      *>    pb8491_exit_raisers_lib.cbl]
      *> build: ["pb8491_exit_classes_lib.cbl > P8491XEC",
      *>    "pb8491_exit_raisers_lib.cbl > P8491XRS", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8491. 14.9.14.3 syntax rule 5: "the class
      *> identified by that object-class-name or one of the superclasses
      *> of that class" is specified in the RAISING phrase, and an
      *> interface conforms to one specified there; 14.2.2 syntax rules
      *> 8 and 9 ask only that the REPOSITORY paragraph name the class or
      *> interface of the phrase. The exception classes, the raising
      *> elements and this program are three compilation groups, so each
      *> class is known by its identity in the external repository
      *> (12.3.8.3 syntax rules 6 and 9) and never by the word one group
      *> writes for it.
      *> 14.6.13.1.5 item 2 executes the declarative of an applicable
      *> class or interface and execution goes on as after a normal
      *> return.
      *> Each line can fail: a RAISING phrase that is matched by the word
      *> refuses the raising group, and a declarative that is not found
      *> ends the run unit.
      *> EXIT METHOD is a statement of 2002 and 2014 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8491EXT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RSR AS "P8491-Exiter"
           CLASS ERR AS "P8491X-Error"
           CLASS SPEC AS "P8491X-Special"
           INTERFACE TRBL AS "P8491X-Trouble"
           INTERFACE SEV AS "P8491X-Severe".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O OBJECT REFERENCE RSR.
       01 V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0-S SECTION.
           USE AFTER EXCEPTION OBJECT SPEC.
       D0-P.
           DISPLAY "  SPECIAL".
       D1-S SECTION.
           USE AFTER EXCEPTION OBJECT TRBL.
       D1-P.
           DISPLAY "  TROUBLE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE RSR "New" RETURNING O
           DISPLAY "CLASS"
           INVOKE O "BY-CLASS"
           DISPLAY "SUBCLASS OBJECT"
           INVOKE O "BY-SUPERCLASS"
           DISPLAY "FACTORY"
           INVOKE O "BY-FACTORY"
           DISPLAY "INTERFACE"
           INVOKE O "BY-INTERFACE"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM P8491EXT.
