      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p7
      *> rules: [2002-RV-15.3.1-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p7 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: For a numeric or integer function with no equivalent
      *> arithmetic expression whose definition does not fix the value,
      *> what does the implementor return? 2002 leaves this to the
      *> implementor, so no output is fixed. Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2).
       01 WS-B PIC 9(2).
       01 WS-C PIC S9(2) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
           COMPUTE WS-A = FUNCTION MAX(3 7 5)
           COMPUTE WS-B = FUNCTION LENGTH("ABCD")
           COMPUTE WS-C = FUNCTION INTEGER(-2.5)
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           STOP RUN.
