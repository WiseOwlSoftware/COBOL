      *>--- conformance-case
      *> id: pb8104-display-self
      *> rules: [SR-14.9.11.3-1, 2002-SR-14.8.10.2-1, 2014-SR-14.9.10.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> SELF is an identifier (format 6) of class object, which
      *> 2002:14.8.10.2 SR1, 2014:14.9.10.2 SR1 and 2023:14.9.11.3 SR1
      *> exclude from identifier-1 (kb/Work PB8104).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8104G INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE AS "BASE".
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SELF
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB8104G.
