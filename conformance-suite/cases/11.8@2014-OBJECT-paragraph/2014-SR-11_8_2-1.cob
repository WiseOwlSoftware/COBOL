      *>--- conformance-case
      *> id: 2014-SR-11_8_2-1
      *> rules: [2002-SR-11.7.2-1, 2014-SR-11.8.2-1, SR-11.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_8_2-1-control
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR1 (§2014:11.8.2 SR1, §2002:11.7.2 SR1):
      *> "Interface-name-1 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of the containing class
      *> definition." K1821B is in the REPOSITORY paragraph of the
      *> class, but it is a class. Fails if the name is looked up there
      *> whatever it names. In the control K1821BK is an interface.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS K1821B.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS K1821B.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS K1821B.
       END OBJECT.
       END CLASS K1821.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1821M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1821M.
