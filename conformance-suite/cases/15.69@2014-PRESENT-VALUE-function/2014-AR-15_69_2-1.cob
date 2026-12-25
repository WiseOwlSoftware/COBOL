      *>--- conformance-case
      *> id: 2014-AR-15_69_2-1
      *> rules: [2014-AR-15.69.2-1, 2002-AR-15.61.2-1, AR-15.74.3-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument rule states the number, class,
      *>    category or type of an argument, and SR8 of the
      *>    function-identifier sends to it"}
      *> control: present_value_of_two_amounts
      *> source-format: fixed
      *>---
      *> §2014:15.69.2 AR1: "Argument-1 and argument-2 shall be of the
      *> class numeric." The format of PRESENT-VALUE repeats
      *> argument-2, so the rule holds for each amount. A, the second
      *> one, is alphanumeric; the first is numeric. The control has B,
      *> a numeric item, in its place.
      *> Fails if only the first amount is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVTWOAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "100".
       01 B PIC 9(3) VALUE 100.
       01 R PIC 9(6)V99.
       01 RE PIC Z(5)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(0 100 A)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
