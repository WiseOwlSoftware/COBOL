      *>--- conformance-case
      *> id: property-without-set-is-added-to
      *> rules: [SR-8.4.3.9.3-4, 2014-SR-8.4.2.9.2-4,
      *>    2002-SR-8.4.2.9.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-without-set-is-added-to-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.2 SR4 (§2014:8.4.2.9.2 SR4, §2023:8.4.3.9.3
      *> SR4): "If the object property is used as a receiving item,
      *> a set property method shall exist for property-name-1 in
      *> the object referenced by identifier-1". PV has a get
      *> property method and no set property method. The MOVE only
      *> uses its value. ADD also stores the sum in it.
      *> Fails if a compiler takes the operand of ADD for a sending
      *> item alone, finds the get property method and accepts the
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M108PAK
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M108PAK.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M108PAK "NEW" RETURNING O.
           MOVE PV OF O TO W.
           DISPLAY W.
<<         ADD 1 TO PV OF O.
           DISPLAY "ADDED".
           STOP RUN.
       END PROGRAM M108PA.

       IDENTIFICATION DIVISION.
       CLASS-ID. M108PAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9 VALUE 7 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS M108PAK.
