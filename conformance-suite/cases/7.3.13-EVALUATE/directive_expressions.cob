*>--- conformance-case
*> id: directive_expressions
*> rules: [SR-7.3.13.3-1, SR-7.3.13.3-10, GR-7.3.13.4-4, 2002-SR-7.2.10.2-1, 2002-SR-7.2.10.2-10,
*>    2014-SR-7.3.10.2-4, 2014-SR-7.3.10.2-11]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> ISO §2023:7.3.6 / §2023:7.3.7 / §2023:7.3.8 (ledger C2) — compile-time EXPRESSION evaluation in conditional-compilation
      *> directives. >>DEFINE now EVALUATES a MULTI-TOKEN arithmetic operand (was silently bound to its first
      *> token) and a boolean-literal operand (a boolean EXPRESSION operand is a 2023 DEFINE format, kb/Work PB5601); >>IF (a constant-conditional-expression) and >>EVALUATE select
      *> the surviving source lines by the evaluated values. LVL = 2*3+1 = 7; FLG = B"1111".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEXPR.
       PROCEDURE DIVISION.
       MAIN.
      >>DEFINE LVL AS 2 * 3 + 1
      >>DEFINE FLG AS B"1111"
      >>IF LVL = 7
           DISPLAY "LVL-IS-7".
      >>ELSE
           DISPLAY "LVL-WRONG".
      >>END-IF
      >>IF FLG = B"1111"
           DISPLAY "FLG-ALL-ONES".
      >>END-IF
      >>EVALUATE LVL
      >>WHEN 1 THROUGH 5
           DISPLAY "LOW".
      >>WHEN 6 THROUGH 10
           DISPLAY "MID".
      >>WHEN OTHER
           DISPLAY "HIGH".
      >>END-EVALUATE
           STOP RUN.
