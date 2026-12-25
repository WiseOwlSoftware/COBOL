      *>--- conformance-case
      *> id: perform_times_integer_function_and_item
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2,
      *>    SR-14.9.28.3-2, 2014-SR-14.9.27.2-2, 2002-SR-14.8.27.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 b) (§2014:5.5, §2002:5.4): an integer intrinsic
      *> function and a fixed-point item without positions to the right
      *> of the radix point are the integers PERFORM TIMES asks for.
      *> INTEGER (2.5) is 2: two executions, then three more.
      *> The control of perform-times-function-not-an-integer-function
      *> and perform-times-floating-point-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMSINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM COUNT-IT FUNCTION INTEGER (2.5) TIMES.
           IF CNT = 2 DISPLAY "TWO".
           PERFORM COUNT-IT X TIMES.
           IF CNT = 5 DISPLAY "THREE MORE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
