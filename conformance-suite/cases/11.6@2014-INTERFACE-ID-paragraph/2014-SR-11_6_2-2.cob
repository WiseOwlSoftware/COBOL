      *>--- conformance-case
      *> id: 2014-SR-11_6_2-2
      *> rules: [2002-SR-11.5.2-2, 2014-SR-11.6.2-2, SR-11.6.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_6_2-2-control
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR2 (§2014:11.6.2 SR2, §2002:11.5.2 SR2):
      *> "Interface-name-2 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of this source element." K1622 is
      *> in the REPOSITORY paragraph of I1622B, but it is a class.
      *> Fails if the name is looked up there whatever it names. In the
      *> control K1622K is an interface.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1622 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS K1622.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. I1622B INHERITS FROM K1622.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K1622.
       END INTERFACE I1622B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1622M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1622M.
