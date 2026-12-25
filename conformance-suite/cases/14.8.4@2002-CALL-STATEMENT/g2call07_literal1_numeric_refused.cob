      *>--- conformance-case
      *> id: g2call07_literal1_numeric_refused
      *> rules: [2002-SR-14.8.4.2-2, 2014-SR-14.9.4.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2call07_literal1_numeric_refused-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR2 (§2014:14.9.4.2 SR2), under the heading of
      *> every format: "Literal-1 shall be an alphanumeric or national
      *> literal". 123 is a numeric literal, in the format that has the
      *> ON OVERFLOW phrase. The control writes a program-name in
      *> quotation marks. Fails if a compiler checks literal-1 only in
      *> the format that has ON EXCEPTION. The accepted categories are
      *> those of g2call06_literal1_categories.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTN.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL 123 ON OVERFLOW DISPLAY "OVF" END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTNS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           EXIT PROGRAM.
       END PROGRAM G2LTNS.
       END PROGRAM G2LTN.
