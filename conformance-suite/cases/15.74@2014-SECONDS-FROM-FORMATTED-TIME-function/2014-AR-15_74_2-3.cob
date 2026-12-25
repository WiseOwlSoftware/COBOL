      *>--- conformance-case
      *> id: 2014-AR-15_74_2-3
      *> rules: [2014-AR-15.74.2-3, AR-15.79.3-3]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: 2014-AR-15_74_2-3-legal
      *> source-format: fixed
      *>---
      *> §2014:15.74.2 AR3, §2023:15.79.3 AR3: "Argument-2 shall have the
      *> same type as argument-1." The format is national and T is
      *> alphanumeric. Fails in a compiler that refuses a national
      *> argument-2 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6)V99.
       01 E PIC ZZZZZ9.99.
       01 D PIC X(8) VALUE "20230101".
       01 T PIC X(6) VALUE "123456".
       01 N PIC N(6) VALUE N"123456".
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION SECONDS-FROM-FORMATTED-TIME(
<<             N"hhmmss" T)
           STOP RUN.
