      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2fac02-factory-picture-nonconforming
      *> rules: [2002-SR-11.3.2-2]
      *> portable: unverified
      *>---
      *> §2002:11.3.2 SR2 - refused: G2F2XC's factory SPEAK takes PIC
      *> 9(8) where the G2F2XI prototype takes PIC 9(4), so the factory
      *> interface does not conform: §2002:9.3.7.1.2 GR3 requires
      *> 'the same ANY LENGTH, BLANK WHEN ZERO, JUSTIFIED, PICTURE,
      *> SIGN, and USAGE clauses'. SR1 holds (G2F2XI is in the
      *> REPOSITORY).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2F2X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F2XC
           INTERFACE G2F2XI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2F2XI.
       01 N PIC 9(4) VALUE 42.
       01 V PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET S TO G2F2XC.
           INVOKE S "SPEAK" USING N.
           INVOKE S "GETV" RETURNING V.
           DISPLAY "GOT " V.
           INVOKE S "HELLO".
           STOP RUN.
       END PROGRAM G2F2X01.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2F2XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       END INTERFACE G2F2XI.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F2XB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "BASE HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G2F2XB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F2XC INHERITS FROM G2F2XB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F2XB
           INTERFACE G2F2XI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS G2F2XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(8).
       PROCEDURE DIVISION USING P.
           DISPLAY "FAC SPEAK " P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS G2F2XC.
      *>--- test
      *> id: g2fac03-factory-returning-nonconforming
      *> rules: [2002-SR-11.3.2-2]
      *> portable: unverified
      *>---
      *> §2002:11.3.2 SR2 - refused: the G2F3XI prototype GETV has a
      *> RETURNING phrase and G2F3XC's factory GETV has none;
      *> §2002:9.3.7.1.2 GR4: 'The presence or absence of the
      *> procedure division RETURNING phrase is the same in the
      *> corresponding methods'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2F3X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F3XC
           INTERFACE G2F3XI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2F3XI.
       01 N PIC 9(4) VALUE 42.
       01 V PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET S TO G2F3XC.
           INVOKE S "SPEAK" USING N.
           INVOKE S "GETV" RETURNING V.
           DISPLAY "GOT " V.
           INVOKE S "HELLO".
           STOP RUN.
       END PROGRAM G2F3X01.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2F3XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       END INTERFACE G2F3XI.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F3XB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "BASE HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G2F3XB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F3XC INHERITS FROM G2F3XB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F3XB
           INTERFACE G2F3XI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS G2F3XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "FAC SPEAK " P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       PROCEDURE DIVISION.
           DISPLAY "NO RETURN".
       END METHOD GETV.
       END FACTORY.
       END CLASS G2F3XC.
      *>--- test
      *> id: g2fac04-factory-method-missing
      *> rules: [2002-SR-11.3.2-2]
      *> portable: unverified
      *>---
      *> §2002:11.3.2 SR2 - refused: G2F4XC's factory implements G2F4XI
      *> but neither writes nor inherits GETV; §2002:9.3.7.1.2 GR1:
      *> 'For every method in interface-2 there is a method in
      *> interface-1 with the same name' fails, so no conformance.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2F4X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F4XC
           INTERFACE G2F4XI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2F4XI.
       01 N PIC 9(4) VALUE 42.
       01 V PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET S TO G2F4XC.
           INVOKE S "SPEAK" USING N.
           INVOKE S "GETV" RETURNING V.
           DISPLAY "GOT " V.
           INVOKE S "HELLO".
           STOP RUN.
       END PROGRAM G2F4X01.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2F4XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       END INTERFACE G2F4XI.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F4XB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "BASE HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G2F4XB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2F4XC INHERITS FROM G2F4XB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2F4XB
           INTERFACE G2F4XI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS G2F4XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "FAC SPEAK " P.
       END METHOD SPEAK.
       END FACTORY.
       END CLASS G2F4XC.
      *>--- test
      *> id: g2fac01_factory_conforms
      *> rules: [2002-SR-11.3.2-2, 2002-GR-11.3.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.3.2 SR2 - a factory that IMPLEMENTS an interface whose
      *> factory interface conforms to it (9.3.7.1.2) is accepted, and
      *> §2002:11.3.3 GR1 - the factory object then implements G2FACI.
      *> G2FACI has SPEAK (USING PIC 9(4)), GETV (RETURNING PIC 99) and
      *> HELLO. G2FACC's factory writes SPEAK and GETV with the same
      *> PICTURE/USAGE and RETURNING presence (9.3.7.1.2 rules 1, 3, 4);
      *> HELLO is not written there but inherited from G2FACB's factory,
      *> and §2002:9.3.7.1.1 puts inherited methods in the interface.
      *> Legs: a compiler that omits inherited factory methods from the
      *> factory interface refuses the program (SR2 wrongly applied);
      *> one that does not bind S to the factory fails SET (GR1/GR2a).
      *> Expected: SPEAK shows P (PIC 9(4), value 42) -> FAC SPEAK 0042;
      *> GETV moves 7 to R PIC 99 -> GOT 07; HELLO -> BASE HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FAC01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2FACC
           INTERFACE G2FACI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE G2FACI.
       01 N PIC 9(4) VALUE 42.
       01 V PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET S TO G2FACC.
           INVOKE S "SPEAK" USING N.
           INVOKE S "GETV" RETURNING V.
           DISPLAY "GOT " V.
           INVOKE S "HELLO".
           GOBACK.
       END PROGRAM G2FAC01.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2FACI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       END INTERFACE G2FACI.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2FACB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "BASE HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G2FACB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2FACC INHERITS FROM G2FACB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2FACB
           INTERFACE G2FACI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS G2FACI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "FAC SPEAK " P.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS G2FACC.
