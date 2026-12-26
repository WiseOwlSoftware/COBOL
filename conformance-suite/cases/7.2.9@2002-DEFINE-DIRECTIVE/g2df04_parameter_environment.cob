      *>--- conformance-case
      *> id: g2df04_parameter_environment
      *> rules: [2002-GR-7.2.9.3-4, 2014-GR-7.3.9.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.9.3 GR4 - "If the PARAMETER phrase is specified, the
      *>   value referenced by compilation-variable-name-1 is obtained
      *>   from the operating environment by an implementor-defined
      *>   method when the DEFINE directive is processed. If no value is
      *>   made available from the operating environment,
      *>   compilation-variable-name-1 is not defined."
      *> The method is the implementor's, so the case with a value is a
      *> test of WiseOwl COBOL's own
      *> (suite23_define_parameter_from_the_environment). This one is
      *> compiled with no value made available for its two names.
      *> EXPECTED OUTPUT, DERIVED:
      *>   UNSET-NOT-DEFINED       no value is available, so the name
      *>                           "is not defined" (§2002:7.2.7.3.3
      *>                           GR2).
      *>   OVERRIDE-NOW-UNDEFINED  G2DF04-WAS-SET AS 1, then AS PARAMETER
      *>                           OVERRIDE with no value: the value is
      *>                           obtained "when the DEFINE directive is
      *>                           processed", none is available, so the
      *>                           name is not defined from then on.
      *> How each leg can fail: a value invented for the name prints
      *> UNSET-BAD-DEFINED; keeping the earlier definition prints
      *> OVERRIDE-BAD-STILL-DEFINED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DF04.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE G2DF04-NO-SUCH-VAR AS PARAMETER
       >>IF G2DF04-NO-SUCH-VAR IS NOT DEFINED
           DISPLAY "UNSET-NOT-DEFINED"
       >>ELSE
           DISPLAY "UNSET-BAD-DEFINED"
       >>END-IF
       >>DEFINE G2DF04-WAS-SET AS 1
       >>DEFINE G2DF04-WAS-SET AS PARAMETER OVERRIDE
       >>IF G2DF04-WAS-SET IS NOT DEFINED
           DISPLAY "OVERRIDE-NOW-UNDEFINED"
       >>ELSE
           DISPLAY "OVERRIDE-BAD-STILL-DEFINED"
       >>END-IF
           STOP RUN.
