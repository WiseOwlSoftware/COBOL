      *>--- conformance-case
      *> id: combined-datetime-alphanumeric-time
      *> rules: [2014-AR-15.16.2-2, AR-15.17.3-2]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: 2014-AR-15_16_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2023:15.17.3 AR2, §2014:15.16.2 AR2: "Argument-2 shall be in
      *> standard numeric time form." §2023:15.5.5: "A value in standard
      *> numeric time form is a numeric value representing seconds past
      *> midnight." The literal is alphanumeric.
      *> Fails in a compiler that reads the digits of argument-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(7)V9 VALUE 100.5.
       01 I PIC 9(7) VALUE 100.
       01 R PIC Z(6)9.9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R =
<<             FUNCTION COMBINED-DATETIME(I, "1")
           DISPLAY R
           STOP RUN.
