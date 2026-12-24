      *>--- conformance-case
      *> id: pb7833_parameterized_interface_by_literal
      *> rules: [SR-12.3.8.3-9, SR-12.3.8.3-7, 2014-SR-12.3.7.2-9,
      *>    2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-9, 2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR9a (§2014:12.3.7.2,
      *> §2002:12.2.7.2): "If literal-2 is specified, there shall be
      *> information in the external repository for the interface
      *> literal-2." The literal "PB7833X4" is the externalized name of
      *> the parameterized interface PB7833I2, so the word PB7833OI
      *> names that interface, and the EXPANDS phrase that names
      *> PB7833OI, "defined in the same REPOSITORY paragraph" (SR7),
      *> expands it. The class implements the expansion; its method
      *> displays SAID.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB7833I2 AS "PB7833X4" USING PRM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRM2.
       PROCEDURE DIVISION.
       METHOD-ID. SAYIT.
       PROCEDURE DIVISION.
       END METHOD SAYIT.
       END INTERFACE PB7833I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7833K3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB7833OI AS "PB7833X4"
           INTERFACE PB7833XI EXPANDS PB7833OI USING BASE.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB7833XI.
       PROCEDURE DIVISION.
       METHOD-ID. SAYIT.
       PROCEDURE DIVISION.
           DISPLAY "SAID".
       END METHOD SAYIT.
       END FACTORY.
       END CLASS PB7833K3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7833K3.
       PROCEDURE DIVISION.
           INVOKE PB7833K3 "SAYIT"
           STOP RUN.
       END PROGRAM PB7833M6.
