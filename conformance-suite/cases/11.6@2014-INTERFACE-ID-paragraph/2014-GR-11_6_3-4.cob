      *>--- conformance-case
      *> id: 2014-GR-11_6_3-4
      *> rules: [2002-GR-11.5.3-4, 2014-GR-11.6.3-4, GR-11.6.4-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    where the source text of the definition may write the word"}
      *> control: 2014-GR-11_6_3-4-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.5.3 GR4: "Parameter-name-1 shall be specified within
      *> this interface definition only where a class-name or an
      *> interface-name is permitted." T is the parameter-name of the
      *> interface, and the linkage section of its method prototype
      *> declares it a data-name. The control names the item with
      *> another word.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1634 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
<<     01 T PIC X.
       PROCEDURE DIVISION USING X.
       END METHOD PUT-IT.
       END INTERFACE I1634.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1634M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM GR1634M.
