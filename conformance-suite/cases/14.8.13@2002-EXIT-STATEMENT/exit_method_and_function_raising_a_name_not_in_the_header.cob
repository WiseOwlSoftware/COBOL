      *>--- conformance-case
      *> id: exit_method_and_function_raising_a_name_not_in_the_header
      *> rules: [2014-GR-14.6.12.1.5-T14.81, 2002-GR-14.5.12.1.5-T14.70,
      *>    2002-GR-14.8.13.3-3, 2014-GR-14.9.13.3-3,
      *>    2002-FMT-14.8.13.1, 2014-FMT-14.9.13.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.3 GR3 c) 1. (§2002:14.8.13.3): for an EC-USER
      *> condition that is not specified in the RAISING phrase of the
      *> procedure division header, "the EC-RAISING-NOT-SPECIFIED
      *> exception condition is set to exist in the activating runtime
      *> element instead of the EC-USER exception condition". Table 14
      *> gives it for "EXIT ... RAISING".
      *> A method and a function raise EC-USER-UND, which neither header
      *> names, and leave their declaratives by EXIT METHOD and EXIT
      *> FUNCTION with RAISING LAST EXCEPTION. In the caller the
      *> procedure of EC-RAISING-NOT-SPECIFIED runs once after the
      *> INVOKE and once after the function reference, and that of
      *> EC-USER-UND never. Fails if the name is replaced only where a
      *> program returns to a CALL statement.
       >>TURN EC-RAISING-NOT-SPECIFIED EC-USER-UND CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M504RNSF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UND.
       D-P.
           EXIT FUNCTION RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       M-P.
           MOVE 5 TO R
           RAISE EXCEPTION EC-USER-UND
           DISPLAY "NOT REACHED F".
       END FUNCTION M504RNSF.
       IDENTIFICATION DIVISION.
       CLASS-ID. M504RNSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UND.
       D-P.
           EXIT METHOD RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       M-P.
           RAISE EXCEPTION EC-USER-UND
           DISPLAY "NOT REACHED M".
       END METHOD MM.
       END OBJECT.
       END CLASS M504RNSC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504RNSM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M504RNSC
           FUNCTION M504RNSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M504RNSC.
       01 V PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING-NOT-SPECIFIED.
       D1-P.
           DISPLAY "NOT-SPECIFIED"
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-UND.
       D2-P.
           DISPLAY "EC-USER PASSED ON".
       END DECLARATIVES.
       M SECTION.
       M-P.
           INVOKE M504RNSC "NEW" RETURNING O
           DISPLAY "METHOD"
           INVOKE O "MM"
           DISPLAY "AFTER THE METHOD"
           DISPLAY "FUNCTION"
           MOVE FUNCTION M504RNSF TO V
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM M504RNSM.
