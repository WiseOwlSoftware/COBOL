      *>--- conformance-case
      *> id: property-without-set-is-added-to
      *> rules: [SR-8.4.3.9.3-4, 2014-SR-8.4.2.9.2-4,
      *>    2002-SR-8.4.2.9.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-without-set-is-added-to-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.2 SR4 (§2014:8.4.2.9.2 SR4, §2023:8.4.3.9.3
      *> SR4): "If the object property is used as a receiving item, a
      *> set property method shall exist for property-name-1 in the
      *> object referenced by identifier-1". PV has a get property
      *> method and no set property method. ADD uses the value of PV
      *> and stores the sum in it.
      *> Fails if a compiler asks for the get property method alone
      *> where the property is a sending and a receiving operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPADS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPADSK
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PROPADSK.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PROPADSK "NEW" RETURNING O.
           MOVE PV OF O TO W.
           DISPLAY W.
<<         ADD 1 TO PV OF O.
           MOVE PV OF O TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PROPADS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PROPADSK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 4 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PROPADSK.
