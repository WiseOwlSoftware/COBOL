      *>--- conformance-case
      *> id: pb58-concat-comp
      *> rules: [AR-15.18.3-3, AR-15.18.3-2]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "SR8 of the function-identifier sends to it"}
      *> control: pb58-concat-comp-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:15.18.3 AR3: "If argument-1 or argument-2 is numeric, it
      *> shall be usage display or national and shall be an unsigned
      *> integer." C9 is an unsigned integer of usage BINARY. AR2 says
      *> the same of every argument: none is usage national, so "all
      *> arguments shall be usage display". Fails if only the sign and
      *> the decimal places of a numeric argument are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C9 PIC 9(3) USAGE BINARY VALUE 5.
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION CONCAT("A" C9) TO T
           DISPLAY T
           STOP RUN.
