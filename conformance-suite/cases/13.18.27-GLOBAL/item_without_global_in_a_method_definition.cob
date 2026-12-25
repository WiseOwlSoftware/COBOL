      *>--- conformance-case
      *> id: item_without_global_in_a_method_definition
      *> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
      *>    2002-SR-13.16.25.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be
      *> specified in a factory definition, an instance definition, or
      *> a method definition."
      *> The control of global-in-a-method-definition: the same program
      *> with the violation removed (the entry has no GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C116.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C116.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C117.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  G PIC X.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS C5C117.
