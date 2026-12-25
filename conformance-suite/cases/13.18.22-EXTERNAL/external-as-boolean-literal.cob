      *>--- conformance-case
      *> id: external-as-boolean-literal
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3,
      *>    2002-SR-13.16.20.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-external-as-numeric-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR3 (§2014:13.18.22.2 SR3, §2002:13.16.20.2
      *> SR3): "Literal-1 shall be an alphanumeric or national
      *> literal". The literal of the AS phrase is boolean. Fails if
      *> numeric literals alone are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X EXTERNAL AS B"101".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
