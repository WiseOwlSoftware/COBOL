      *>--- conformance-case
      *> id: pb1401-numeric-function-alphabet-name
      *> rules: [2002-SR-8.8.4.1.3.2-3, 2014-SR-8.8.4.1.3.2-3,
      *>    SR-8.8.4.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1401-numeric-function-alphabet-name-control
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.3.2 SR3 (§2023:8.8.4.4.3 SR3): "If identifier-1
      *> is a function-identifier, it shall reference an alphanumeric
      *> or national function." SQRT is a numeric function. No other
      *> syntax rule of the class condition names a numeric operand
      *> beside an alphabet-name. Fails if only a boolean function is
      *> refused, or a numeric function is tested by its digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1401NEGSR3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF FUNCTION SQRT(4) IS AL
               DISPLAY "IN-SET"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
