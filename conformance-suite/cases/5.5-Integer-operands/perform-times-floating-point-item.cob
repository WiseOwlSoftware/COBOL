      *>--- conformance-case
      *> id: perform-times-floating-point-item
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2,
      *>    SR-14.9.28.3-2, 2014-SR-14.9.27.2-2, 2002-SR-14.8.27.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_times_integer_function_and_item
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 b) 2 (§2014:5.5, §2002:5.4): where an integer is
      *> required, a data item is "a fixed-point numeric data item".
      *> §2023:14.9.28.3 SR2: "Identifier-1 shall be an integer." X on
      *> the marked line is a floating-point item, whatever its value.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMSFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-LONG VALUE 3.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM COUNT-IT FUNCTION INTEGER (2.5) TIMES.
           IF CNT = 2 DISPLAY "TWO".
<<         PERFORM COUNT-IT X TIMES.
           IF CNT = 5 DISPLAY "THREE MORE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
