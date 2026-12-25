      *>--- conformance-case
      *> id: set-size-of-fixed-item
      *> rules: [SR-14.9.39.3-33]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: set-size-of-fixed-item-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR33. data-name-3 of the marked SET statement
      *> is not a dynamic-length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  D PIC X(8) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET SIZE OF D TO 5
           DISPLAY "DONE".
           STOP RUN.
