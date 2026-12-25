      *>--- conformance-case
      *> id: inherited_data_per_instance_and_factory
      *> rules: [GR-9.3.9-p2, 2002-GR-9.3.9-p2, 2014-GR-9.3.9-p2,
      *>    2002-GR-8.4.5.1.1-p1, 2002-GR-9.3.9-p1, 2014-GR-9.3.9-p1,
      *>    GR-9.3.9-p1, 2014-GR-16.2.1.1-1]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.9 p2 (GR-9.3.9-p2): "The inherited
      *> data definitions define data for every instance object of the
      *> subclass and for its factory object. Each instance object has
      *> its own copy of inherited data, distinct from the copy
      *> belonging to an instance object of an inherited class."
      *> Two instances must each have their own copy of inherited data,
      *> two superclasses both contribute, inherited object files and
      *> factory data are separate per subclass, and own data of an
      *> inherited name is distinct. Shared storage changes a count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12A
           CLASS S12B
           CLASS S12C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 USAGE OBJECT REFERENCE S12C.
       01 C2 USAGE OBJECT REFERENCE S12C.
       01 B1 USAGE OBJECT REFERENCE S12B.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S12C "NEW" RETURNING C1
           INVOKE S12C "NEW" RETURNING C2
           INVOKE S12B "NEW" RETURNING B1
           INVOKE C1 "SETBBB" USING "C1B"
           INVOKE C1 "SHOWAAA"
           INVOKE C1 "SHOWBBB"
           INVOKE C2 "SHOWAAA"
           INVOKE C2 "SHOWBBB"
           INVOKE B1 "SHOWBBB"
           INVOKE C1 "SHOWC"
           INVOKE S12B "BUMPBBB"
           INVOKE S12B "BUMPBBB"
           INVOKE S12C "BUMPBBB"
           INVOKE S12C "BUMPAAA"
           INVOKE C1 "OPAAA"
           INVOKE C1 "OPBBB"
           INVOKE C1 "CLBBB"
           INVOKE C1 "CLAAA"
           STOP RUN.
       END PROGRAM S12M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       01 KE PIC X.
       PROCEDURE DIVISION.
       METHOD-ID. BUMPAAA.
       PROCEDURE DIVISION.
           ADD 1 TO K
           MOVE K TO KE
           DISPLAY "FAC S12A " KE.
       END METHOD BUMPAAA.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s12AAA.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 V PIC X(3) VALUE "AAA".
       01 T.
          05 E PIC X OCCURS 3 INDEXED BY IX VALUE "1".
       01 FS PIC XX.
       01 N PIC 9(3) VALUE 100.
          88 BIG VALUE 100 THRU 199.
       01 NR REDEFINES N PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SETAAA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING P.
           MOVE P TO V
           ADD 1 TO N.
       END METHOD SETAAA.
       METHOD-ID. SHOWAAA.
       PROCEDURE DIVISION.
           SET IX TO 2
           IF BIG DISPLAY "S12A " V NR E(IX) " BIG"
           ELSE DISPLAY "S12A " V NR E(IX)
           END-IF.
       END METHOD SHOWAAA.
       METHOD-ID. OPAAA.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OPEN " FS.
       END METHOD OPAAA.
       METHOD-ID. CLAAA.
       PROCEDURE DIVISION.
           CLOSE F
           DISPLAY "CLOSE " FS.
       END METHOD CLAAA.
       END OBJECT.
       END CLASS S12A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 KE PIC X.
       PROCEDURE DIVISION.
       METHOD-ID. BUMPBBB.
       PROCEDURE DIVISION.
           ADD 1 TO K
           MOVE K TO KE
           DISPLAY "FAC S12B " KE.
       END METHOD BUMPBBB.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s12BBB.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 V PIC X(3) VALUE "BBB".
       01 T.
          05 E PIC X OCCURS 3 INDEXED BY IX VALUE "2".
       01 FS PIC XX.
       01 N PIC 9(3) VALUE 200.
          88 BIG VALUE 100 THRU 199.
       01 NR REDEFINES N PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SETBBB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING P.
           MOVE P TO V
           ADD 1 TO N.
       END METHOD SETBBB.
       METHOD-ID. SHOWBBB.
       PROCEDURE DIVISION.
           SET IX TO 2
           IF BIG DISPLAY "S12B " V NR E(IX) " BIG"
           ELSE DISPLAY "S12B " V NR E(IX)
           END-IF.
       END METHOD SHOWBBB.
       METHOD-ID. OPBBB.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OPEN " FS.
       END METHOD OPBBB.
       METHOD-ID. CLBBB.
       PROCEDURE DIVISION.
           CLOSE F
           DISPLAY "CLOSE " FS.
       END METHOD CLBBB.
       END OBJECT.
       END CLASS S12B.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12C INHERITS FROM S12A S12B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12A
           CLASS S12B.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(2) VALUE "CC".
       01 E PIC X VALUE "E".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       PROCEDURE DIVISION.
           DISPLAY "C " V E.
       END METHOD SHOWC.
       END OBJECT.
       END CLASS S12C.
