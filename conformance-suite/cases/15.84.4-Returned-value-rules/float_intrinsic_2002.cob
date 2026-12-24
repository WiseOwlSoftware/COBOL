      *>--- conformance-case
      *> id: float_intrinsic_2002
      *> rules: [RV-15.84.4-4]
      *> accept: [2002]
      *> requires: [2002-B.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the expected lines are the shortest round-trip text of an IEEE binary64
      *>   value. FLOAT-LONG is no usage of the 1985 USAGE format (§1985:VI.5.14.2); in 2002
      *>   "The size and permitted range of values for these fields is defined by the
      *>   implementor" (§2002:13.16.58.3 GR12), and the conversion DISPLAY makes is the
      *>   implementor's (§2002:14.8.10.3 GR1), so no digit string is fixed by the standard.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTINT.
      *> a transcendental intrinsic and a division into a FLOAT-LONG
      *> receiver keep the receiver's full precision, not a scale-9
      *> fixed-point quantize.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION SQRT(2).
           DISPLAY "SQRT=" WS-R.
           COMPUTE WS-R = 10 / 3.
           DISPLAY "DIV=" WS-R.
           STOP RUN.
