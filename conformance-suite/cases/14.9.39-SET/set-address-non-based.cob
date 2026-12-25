      *>--- conformance-case
      *> id: set-address-non-based
      *> rules: [SR-14.9.39.3-18, GR-14.9.39.4-13,
      *>    2014-SR-14.9.35.2-18, 2002-SR-14.8.35.2-18]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the violation is
      *>    in the words the source writes"}
      *> control: set-address-non-based-control
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
<<         SET ADDRESS OF W TO P.
           DISPLAY "DONE"
           STOP RUN.
