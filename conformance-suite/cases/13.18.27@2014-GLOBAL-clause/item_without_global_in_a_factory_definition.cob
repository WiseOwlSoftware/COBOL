      *>--- conformance-case
      *> id: item_without_global_in_a_factory_definition
      *> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
      *>    2002-SR-13.16.25.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be
      *> specified in a factory definition, an instance definition, or
      *> a method definition."
      *> The control of 2014-SR-13_18_27_2-4: the same program with the
      *> violation removed (the entry has no GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C114.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C114.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C115.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS C5C115.
