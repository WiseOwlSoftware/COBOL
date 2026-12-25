      *>--- conformance-case
      *> id: locale-time-from-seconds-of-an-alphanumeric-literal
      *> rules: [AR-15.54.3-1, 2014-AR-15.50.2-1]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: AR-15_54_3-1
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax rule:
      *> "Specific rules governing the number, class, category, and type
      *> of argument-1 are given for intrinsic functions in the
      *> definition of that intrinsic function".
      *> §2014:15.50.2 AR1 and §2023:15.54.3 AR1 are such a rule:
      *> "Argument-1 shall be a numeric value in standard numeric time
      *> form." "86399" is an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTFSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SECS PIC 9(5) VALUE 3661.
       PROCEDURE DIVISION.
           IF FUNCTION LOCALE-TIME-FROM-SECONDS(WS-SECS)
              = FUNCTION LOCALE-TIME("010101")
               DISPLAY "SAME 3661"
           ELSE
               DISPLAY "DIFF 3661"
           END-IF
<<         IF FUNCTION LOCALE-TIME-FROM-SECONDS("86399")
              = FUNCTION LOCALE-TIME("235959")
               DISPLAY "SAME 86399"
           ELSE
               DISPLAY "DIFF 86399"
           END-IF
           STOP RUN.
