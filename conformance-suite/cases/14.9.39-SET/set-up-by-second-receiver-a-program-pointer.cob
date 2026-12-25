      *>--- conformance-case
      *> id: set-up-by-second-receiver-a-program-pointer
      *> rules: [SR-14.9.39.3-23, 2014-SR-14.9.35.2-23,
      *>    2002-SR-14.8.35.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-up-by-second-receiver-a-program-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR23 (§2014:14.9.35.2 SR23, §2002:14.8.35.2
      *> SR22): "Identifier-9 shall be of category data-pointer." P1,
      *> the first item of the marked statement, is a data-pointer. PP,
      *> the second one, is of class pointer too, but of category
      *> program-pointer. Fails if only the first item is checked, or
      *> only the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUP2P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 D PIC X(4) VALUE "ABCD".
       01 L1 PIC X BASED.
       01 L2 PIC X BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 P2 TO ADDRESS OF D
<<         SET P1 PP UP BY 1
           SET ADDRESS OF L1 TO P1
           SET ADDRESS OF L2 TO P2
           DISPLAY L1 L2
           STOP RUN.
