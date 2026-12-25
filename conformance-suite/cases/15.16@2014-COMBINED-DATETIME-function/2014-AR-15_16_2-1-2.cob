      *>--- conformance-case
      *> id: 2014-AR-15_16_2-1-2
      *> rules: [2014-AR-15.16.2-1, AR-15.17.3-1]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: 2014-AR-15_16_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2014:15.16.2 AR1, §2023:15.17.3 AR1: "Argument-1 shall be in
      *> integer date form", which is a positive integer (§2023:15.5.2).
      *> F has a decimal place. Fails in a compiler that takes any
      *> number for argument-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(7)V9 VALUE 100.5.
       01 I PIC 9(7) VALUE 100.
       01 R PIC Z(6)9.9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R =
<<             FUNCTION COMBINED-DATETIME(F, 1)
           DISPLAY R
           STOP RUN.
