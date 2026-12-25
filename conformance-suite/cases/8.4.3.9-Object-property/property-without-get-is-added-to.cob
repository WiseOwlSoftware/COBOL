      *>--- conformance-case
      *> id: property-without-get-is-added-to
      *> rules: [SR-8.4.3.9.3-3, 2014-SR-8.4.2.9.2-3,
      *>    2002-SR-8.4.2.9.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-without-get-is-added-to-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.2 SR3 (§2014:8.4.2.9.2 SR3, §2023:8.4.3.9.3 SR3):
      *> "If the object property is used as a sending item, a get
      *> property method shall exist for property-name-1 in the object
      *> referenced by identifier-1". PV has a set property method and
      *> no get property method. The first statement on it only stores a
      *> value. ADD also uses the value the property had: "For some
      *> statements, an operand is both a sending operand and a
      *> receiving operand" (§2023:14.6.7).
      *> Fails if a compiler asks for the set property method alone
      *> where the property receives the sum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPADD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPADDK
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PROPADDK.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PROPADDK "NEW" RETURNING O.
           MOVE 7 TO PV OF O.
<<         ADD 1 TO PV OF O.
           DISPLAY "ADDED".
           STOP RUN.
       END PROGRAM PROPADD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PROPADDK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PROPADDK.
