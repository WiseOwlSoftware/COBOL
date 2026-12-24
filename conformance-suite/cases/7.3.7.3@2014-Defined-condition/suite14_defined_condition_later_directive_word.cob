      *>--- conformance-case
      *> id: suite14_defined_condition_later_directive_word
      *> rules: [2014-SR-7.3.7.3.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:7.3.7.3.2 SR1: "Compilation-variable-name-1 shall not be
      *> the same as a compiler-directive word."
      *> POP is not in the list of compiler-directive words of this
      *> edition, so it is a compilation-variable-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WW6FFN.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE POP AS 1
       >>IF POP DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
