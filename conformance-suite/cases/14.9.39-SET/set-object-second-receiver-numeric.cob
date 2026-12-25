      *>--- conformance-case
      *> id: set-object-second-receiver-numeric
      *> rules: [SR-14.9.39.3-8, 2014-SR-14.9.35.2-8,
      *>    2002-SR-14.8.35.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-object-second-receiver-numeric-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR8 (§2014:14.9.35.2 SR8, §2002:14.8.35.2
      *> SR8), format 5: "Identifier-3 shall be any item of class
      *> object that is permitted as a receiving item." V, the first
      *> receiver of the marked statement, is an object reference, and
      *> N4, the second one, is numeric. Fails if only the first
      *> receiver is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETOBJ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       01 W USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET U TO NULL
<<         SET V N4 TO U
           IF V = NULL DISPLAY "NULL" END-IF
           STOP RUN.
