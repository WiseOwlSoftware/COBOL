      *>--- conformance-case
      *> id: 2014-SR-11_7_2-6-2
      *> rules: [2014-SR-11.7.2-6, SR-11.7.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-11_7_2-6-2-control
      *> source-format: fixed
      *>---
      *> §2014:11.7.2 SR6 - "and shall have a single RETURNING phrase":
      *> the GET method returns nothing.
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
<<     METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1726M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1726M.
