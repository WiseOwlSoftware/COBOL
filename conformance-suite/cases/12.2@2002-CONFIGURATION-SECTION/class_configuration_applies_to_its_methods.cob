      *>--- conformance-case
      *> id: class_configuration_applies_to_its_methods
      *> rules: [2002-GR-12.2.3-1, 2002-GR-12.2.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.3 GR1: "The entries explicitly or implicitly
      *> specified in the configuration section of a source unit that
      *> contains other source units apply to each directly or
      *> indirectly contained source unit."
      *> §2002:12.2.4.3 GR1: "All clauses of the SOURCE-COMPUTER
      *> paragraph apply to the source unit in which they are
      *> explicitly or implicitly specified and to any source unit
      *> contained within that source unit."
      *> The source unit is a class. Its methods, one of the factory and
      *> one of the instance definition, have no configuration section,
      *> so the comma of 1,5 and of the edited item, and the debugging
      *> line that is compiled, come from the class.
      *> Fails if entries pass to contained programs only: the literal
      *> is refused then, or the line with D is a comment.
       IDENTIFICATION DIVISION.
       CLASS-ID. CFGCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. F-SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9,9.
       PROCEDURE DIVISION.
           MOVE 1,5 TO E
           DISPLAY "FACTORY METHOD " E
      D    DISPLAY "FACTORY METHOD DEBUG"
           EXIT METHOD.
       END METHOD F-SHOW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. O-SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9,9.
       PROCEDURE DIVISION.
           MOVE 2,5 TO E
           DISPLAY "OBJECT METHOD " E
      D    DISPLAY "OBJECT METHOD DEBUG"
           EXIT METHOD.
       END METHOD O-SHOW.
       END OBJECT.
       END CLASS CFGCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CFGCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CFGCLS.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CFGCLS "F-SHOW"
           INVOKE CFGCLS "NEW" RETURNING OBJ
           INVOKE OBJ "O-SHOW"
           STOP RUN.
       END PROGRAM CFGMAIN.
