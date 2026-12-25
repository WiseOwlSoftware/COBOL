      *>--- conformance-case
      *> id: 2014-SR-11_7_2-7
      *> rules: [2014-SR-11.7.2-7, SR-11.7.3-7, 2002-SR-11.6.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_7_2-7-control
      *> source-format: fixed
      *>---
      *> §2014:11.7.2 SR7 - "then the method shall have a single USING
      *> parameter specified in the procedure division header": the SET
      *> method has none.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1172 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       PROCEDURE DIVISION.
<<     METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1727M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1727M.
