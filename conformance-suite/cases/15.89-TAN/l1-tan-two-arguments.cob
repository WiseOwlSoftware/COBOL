      *>--- conformance-case
      *> id: l1-tan-two-arguments
      *> rules: [FMT-15.89.2, AR-15.3-p1, 2014-AR-15.3-p1,
      *>    2002-AR-15.2-p1, RV-15.6-T21.83, 2014-RV-15.6-T22.76,
      *>    2014-FMT-15.82.1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the general format of TAN has one argument, so the
      *>    text of the reference shows the second"}
      *> control: l1-tan-two-arguments-control
      *> source-format: fixed
      *>---
      *> §2023:15.89.2: FUNCTION TAN ( argument-1 ), exactly one argument
      *> and no ellipsis; §2023:15.3: "The definition of a function
      *> specifies the number of arguments required". So a second
      *> argument is not a value the function ignores: the format does
      *> not admit it. l1_tan_format holds the legal shapes.
      *> Fails if anything inside the parentheses is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TANARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V99.
       PROCEDURE DIVISION.
       MAIN.
<<         COMPUTE R = FUNCTION TAN(1, 2).
           DISPLAY "DONE".
           STOP RUN.
