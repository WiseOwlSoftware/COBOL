      *>--- conformance-case
      *> id: g2fac04-factory-method-missing
      *> rules: [2002-SR-11.3.2-2, 2014-GR-9.3.8.1.2-p1,
      *>    2014-SR-11.4.2-2, SR-11.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the violation
      *>    stands in the source text of the FACTORY paragraph"}
      *> control: g2fac04-factory-method-missing-control
      *> source-format: fixed
      *>---
      *> §2002:11.3.2 SR2 (§2014:11.4.2 SR2, §2023:11.4.3 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the factory interface of this class conforms to all
      *> implemented interfaces." G2F4XI has three prototypes. The
      *> factory has a method for the first, SPEAK, and inherits one for
      *> the third, HELLO. It has none for the second, GETV.
      *> Fails if the marked paragraph is accepted in silence: if only
      *> the first prototype of the interface is looked for.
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
           SET S TO G2F4XC
           INVOKE S "SPEAK" USING N
           INVOKE S "GETV" RETURNING V
           IF V = 7
               DISPLAY "SEVEN"
           ELSE
               DISPLAY "ANOTHER"
           END-IF
           INVOKE S "HELLO"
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
<<     FACTORY. IMPLEMENTS G2F4XI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS G2F4XC.
