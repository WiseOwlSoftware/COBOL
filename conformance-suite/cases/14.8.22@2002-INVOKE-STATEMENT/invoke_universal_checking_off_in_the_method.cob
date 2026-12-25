      *>--- conformance-case
      *> id: invoke_universal_checking_off_in_the_method
      *> rules: [2002-GR-14.8.22.3-7, 2014-GR-14.9.22.3-7]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.3 GR7 c) (§2014:14.9.22.3 GR7 c)): "the
      *> EC-OO-UNIVERSAL exception condition is set to exist if checking
      *> for it is enabled in both the invoked method and the activating
      *> runtime element". It is enabled in the program and not in the
      *> class: the condition is not set to exist, and no declarative
      *> runs. W does not conform to the returning item (PIC 9(6), PIC
      *> 9(4)). What follows the violation is not said, so the method
      *> displays nothing and STOP RUN is the next statement: BEFORE is
      *> the whole output, whether or not the run unit continues.
      *> Fails if the checking of the activating element alone decides.
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IUCOFFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IUCOFFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 C USAGE OBJECT REFERENCE IUCOFFC.
       01 W PIC 9(6) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE IUCOFFC "NEW" RETURNING C.
           SET O TO C.
           DISPLAY "BEFORE".
           INVOKE O "TAKE" RETURNING W.
           STOP RUN.
       END PROGRAM IUCOFFP.
       >>TURN EC-OO-UNIVERSAL CHECKING OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. IUCOFFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       PROCEDURE DIVISION RETURNING LK.
       MAIN-P.
           MOVE 5 TO LK.
       END METHOD TAKE.
       END OBJECT.
       END CLASS IUCOFFC.
