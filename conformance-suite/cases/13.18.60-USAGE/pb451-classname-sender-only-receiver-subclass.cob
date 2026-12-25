      *>--- conformance-case
      *> id: pb451-classname-sender-only-receiver-subclass
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-13,
      *>    2014-SR-14.9.35.2-13, 2014-GR-13.18.60.3-21,
      *>    2002-GR-13.16.58.3-14]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the violation is
      *>    in the words the source writes"}
      *> control: pb451-classname-sender-only-receiver-subclass-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR13 a). The receiver of the marked SET
      *> statement is described with the ONLY phrase, and object-class-
      *> name-1 is a subclass of the class it names, not that class. By
      *> §2023:13.18.60.4 GR22 the item shall hold the factory object of
      *> the class it names; §2002:13.16.58.3 GR14 d) says the same, and
      *> SR13 of the 2002 text has no sentence on ONLY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C
           CLASS PB451N2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB451N2C ONLY.
       PROCEDURE DIVISION.
       MAIN.
<<         SET F TO PB451N2D.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB451N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2D INHERITS FROM PB451N2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2D.
