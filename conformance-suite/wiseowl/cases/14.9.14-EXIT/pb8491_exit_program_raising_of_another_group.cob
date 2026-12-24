      *>--- conformance-case
      *> id: pb8491_exit_program_raising_of_another_group
      *> rules: [SR-14.9.14.3-5, SR-14.2.2-8, SR-14.2.2-9,
      *>    GR-14.6.13.1.5-L2.2]
      *> accept: {from: 2002}
      *> files: [pb8491_exit_classes_lib.cbl,
      *>    pb8491_exit_programs_lib.cbl]
      *> build: ["pb8491_exit_classes_lib.cbl > P8491XPC",
      *>    "pb8491_exit_programs_lib.cbl > P8491XPR", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8491. 14.9.14.3 syntax rule 5 a): "the class
      *> identified by that object-class-name or one of the superclasses
      *> of that class" is specified in the RAISING phrase, with the
      *> same FACTORY presence, and b) an interface conforms to one
      *> specified there. The exception classes, the programs that raise
      *> and this program are three compilation groups.
      *> 14.6.13.1.5 item 2 then executes the declarative of an
      *> applicable class or interface: the object of the subclass
      *> meets the one for SPEC, the factory of ERR and the object of
      *> ERR meet the one for the interface both implement.
      *> Each line can fail: a phrase that is matched by the word the
      *> group writes refuses the programs, and a declarative that is
      *> not found ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8491XPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ERR AS "P8491X-Error"
           CLASS SPEC AS "P8491X-Special"
           INTERFACE TRBL AS "P8491X-Trouble"
           INTERFACE SEV AS "P8491X-Severe"
           PROGRAM P8491PC
           PROGRAM P8491PF
           PROGRAM P8491PI.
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
           DISPLAY "SUBCLASS OBJECT"
           CALL P8491PC
           DISPLAY "FACTORY"
           CALL P8491PF
           DISPLAY "INTERFACE"
           CALL P8491PI
           DISPLAY "END"
           STOP RUN.
       END PROGRAM P8491XPG.
