      *>--- conformance-case
      *> id: set-data-pointer-from-program-pointer
      *> rules: [SR-14.9.39.3-17, 2014-SR-14.9.35.2-17,
      *>    2002-SR-14.8.35.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-data-pointer-from-program-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR17 (§2014:14.9.35.2 SR17, §2002:14.8.35.2
      *> SR17): "Identifier-6 shall be of category data-pointer." The
      *> sender of the marked statement is of class pointer too, but of
      *> category program-pointer. Fails if only the class of the
      *> sender is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETDPPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DP USAGE POINTER.
       01  DP2 USAGE POINTER.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET DP TO PP
           DISPLAY "DONE".
           STOP RUN.
