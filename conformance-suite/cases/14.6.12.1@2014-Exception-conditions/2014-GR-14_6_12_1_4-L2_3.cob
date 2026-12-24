      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_4-L2_3
      *> rules: [2014-GR-14.6.12.1.4-L2.3]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.4 GRL2.3 (Exception conditions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.12.1.4-L2.3: propagation through an
      *> activator whose header names a superclass or an interface of
      *> the object
      *> M1 M7 superclass header, M2 M4 interface header, M3 a
      *> subclass header (not applicable), M5 M6 FACTORY.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF1.
       END INTERFACE IF1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF2 INHERITS FROM IF1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IF1.
       END INTERFACE IF2.
       IDENTIFICATION DIVISION.
       CLASS-ID. OB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OB.
       IDENTIFICATION DIVISION.
       CLASS-ID. OS INHERITS FROM OB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB.
       END CLASS OS.
       IDENTIFICATION DIVISION.
       CLASS-ID. OI INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IF1.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS IF1.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IF1.
       END OBJECT.
       END CLASS OI.
       IDENTIFICATION DIVISION.
       CLASS-ID. OSI INHERITS FROM OI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OI.
       END CLASS OSI.
       IDENTIFICATION DIVISION.
       CLASS-ID. OX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IF2.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IF2.
       END OBJECT.
       END CLASS OX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OO2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT OB.
       D1P.
           DISPLAY "  HANDLED OB".
       D2 SECTION.
           USE AFTER EXCEPTION OBJECT IF1.
       D2P.
           DISPLAY "  HANDLED IF1".
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D3P.
           DISPLAY "  EC-OO"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "M1A"
           CALL "M1A"
           DISPLAY "M2A"
           CALL "M2A"
           DISPLAY "M3A"
           CALL "M3A"
           DISPLAY "M4A"
           CALL "M4A"
           DISPLAY "M5A"
           CALL "M5A"
           DISPLAY "M6A"
           CALL "M6A"
           DISPLAY "M7A"
           CALL "M7A"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM OO2.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING OB.
       M1.
           CALL "L1"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M1A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M2A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING IF1.
       M1.
           CALL "L2"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M2A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M3A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING OS.
       M1.
           CALL "L3"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M3A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M4A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING IF1.
       M1.
           CALL "L4"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M4A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M5A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING FACTORY OF OB.
       M1.
           CALL "L1"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M5A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING FACTORY OF OB.
       M1.
           CALL "L6"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M6A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M7A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING OB.
       M1.
           CALL "M8A"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M7A.
       >>PROPAGATE OFF
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M8A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       PROCEDURE DIVISION RAISING OB.
       M1.
           CALL "L1"
           DISPLAY "  WRONG MID"
           GOBACK.
       END PROGRAM M8A.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OS.
       01 T USAGE OBJECT REFERENCE OS.
       PROCEDURE DIVISION RAISING OS.
       M1.
           INVOKE OS "NEW" RETURNING T
           SET O TO T
           GOBACK RAISING O.
       END PROGRAM L1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OSI.
       01 T USAGE OBJECT REFERENCE OSI.
       PROCEDURE DIVISION RAISING OSI.
       M1.
           INVOKE OSI "NEW" RETURNING T
           SET O TO T
           GOBACK RAISING O.
       END PROGRAM L2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OB.
       01 T USAGE OBJECT REFERENCE OB.
       PROCEDURE DIVISION RAISING OB.
       M1.
           INVOKE OB "NEW" RETURNING T
           SET O TO T
           GOBACK RAISING O.
       END PROGRAM L3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OX.
       01 T USAGE OBJECT REFERENCE OX.
       PROCEDURE DIVISION RAISING OX.
       M1.
           INVOKE OX "NEW" RETURNING T
           SET O TO T
           GOBACK RAISING O.
       END PROGRAM L4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OB
           CLASS OS
           CLASS OI
           CLASS OSI
           CLASS OX
           INTERFACE IF1
           INTERFACE IF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE FACTORY OF OS.
       01 T USAGE OBJECT REFERENCE OS.
       PROCEDURE DIVISION RAISING FACTORY OF OS.
       M1.
           SET O TO OS
           GOBACK RAISING O.
       END PROGRAM L6.
