      *>--- conformance-case
      *> id: global-in-a-method-definition
      *> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
      *>    2002-SR-13.16.25.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: item_without_global_in_a_method_definition
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be
      *> specified in a factory definition, an instance definition, or
      *> a method definition."
      *> The GLOBAL clause is written in a method definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M003.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M003.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5L005.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
<<     01  G PIC X IS GLOBAL.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS C5L005.
