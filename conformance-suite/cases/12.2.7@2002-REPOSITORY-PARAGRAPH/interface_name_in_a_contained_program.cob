      *>--- conformance-case
      *> id: interface_name_in_a_contained_program
      *> rules: [2002-GR-12.2.7.3-7, 2014-GR-12.3.7.3-15,
      *>    GR-12.3.8.4-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.3 GR7: "Interface-name-2 is the name of an
      *> interface that may be used throughout the scope of the
      *> containing environment division."
      *> That scope has the contained program: it has no environment
      *> division and declares an object reference of the interface
      *> SPEAKER, through which it invokes the method the class
      *> implements. A compiler that keeps the name to the outer program
      *> refuses the contained one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SPEAKER.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE SPEAKER.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE SPEAKER.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS SPEAKER.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPOKEN".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFSCOPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DOG
           INTERFACE SPEAKER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G IS GLOBAL USAGE OBJECT REFERENCE SPEAKER.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE DOG "NEW" RETURNING G
           CALL "IFINNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE SPEAKER.
       PROCEDURE DIVISION.
       INNER-P.
           SET R TO G
           INVOKE R "SPEAK".
       END PROGRAM IFINNER.
       END PROGRAM IFSCOPE.
