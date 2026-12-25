      *>--- conformance-case
      *> id: perform-times-function-not-an-integer-function
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2,
      *>    SR-14.9.28.3-2, 2014-SR-14.9.27.2-2, 2002-SR-14.8.27.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_times_integer_function_and_item
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 b) 1 (§2014:5.5, §2002:5.4): where an integer is
      *> required, a function is "an integer intrinsic function".
      *> §2023:14.9.28.3 SR2: "Identifier-1 shall be an integer." The
      *> marked line names SQRT, whose type is numeric, whatever the
      *> value of SQRT (4) is.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMSFUNCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         PERFORM COUNT-IT FUNCTION SQRT (4) TIMES.
           IF CNT = 2 DISPLAY "TWO".
           PERFORM COUNT-IT X TIMES.
           IF CNT = 5 DISPLAY "THREE MORE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
