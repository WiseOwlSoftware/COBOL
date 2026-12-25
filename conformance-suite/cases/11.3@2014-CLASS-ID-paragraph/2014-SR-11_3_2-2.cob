      *>--- conformance-case
      *> id: 2014-SR-11_3_2-2
      *> rules: [2002-SR-11.2.2-2, 2014-SR-11.3.2-2, SR-11.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_3_2-2-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.3.2 SR2 (§2002:11.2.2 SR2, §2023:11.3.3 SR2):
      *> "Class-name-2 shall be the name of a class specified in the
      *> REPOSITORY paragraph of this source element." The class
      *> inherits from two classes and its REPOSITORY paragraph
      *> specifies only the first. Fails if only the first name of the
      *> INHERITS clause is looked up. The control specifies both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G22M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM G22M.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22A.
       END CLASS G22A.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22B.
       END CLASS G22B.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. G22C INHERITS FROM G22A G22B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G22A.
       END CLASS G22C.
