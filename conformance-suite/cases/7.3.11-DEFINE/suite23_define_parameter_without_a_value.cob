      *>--- conformance-case
      *> id: suite23_define_parameter_without_a_value
      *> rules: [GR-7.3.11.4-4, FMT-7.3.11.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.4 GR4: "If the PARAMETER phrase is specified, the
      *> value referenced by compilation-variable-name-1 is obtained
      *> from the operating environment by an implementor-defined
      *> method when the DEFINE directive is processed. If no value is
      *> made available from the operating environment,
      *> compilation-variable-name-1 is not defined."
      *> The test is compiled with no value made available for its
      *> names, so neither is defined after its directive. S23-WAS-SET
      *> is defined before that directive is processed, and not after
      *> it. How a value is made available is the implementor's, so the
      *> other case is a test of WiseOwl COBOL's own.
      *> Fails if a name without a value is defined, or if the earlier
      *> value of S23-WAS-SET stands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PARM.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE S23-NO-SUCH-VALUE AS PARAMETER
       >>IF S23-NO-SUCH-VALUE IS DEFINED
           DISPLAY "1 DEFINED"
       >>ELSE
           DISPLAY "1 NOT DEFINED"
       >>END-IF
       >>DEFINE S23-WAS-SET AS 1
       >>IF S23-WAS-SET IS DEFINED
           DISPLAY "2 DEFINED"
       >>ELSE
           DISPLAY "2 NOT DEFINED"
       >>END-IF
       >>DEFINE S23-WAS-SET AS PARAMETER OVERRIDE
       >>IF S23-WAS-SET IS DEFINED
           DISPLAY "3 DEFINED"
       >>ELSE
           DISPLAY "3 NOT DEFINED"
       >>END-IF
           STOP RUN.
