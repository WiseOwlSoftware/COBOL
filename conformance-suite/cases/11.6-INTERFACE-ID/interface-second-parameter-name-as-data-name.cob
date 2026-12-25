      *>--- conformance-case
      *> id: interface-second-parameter-name-as-data-name
      *> rules: [2002-GR-11.5.3-4, 2014-GR-11.6.3-4, GR-11.6.4-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    where the source text of the definition may write the word"}
      *> control: interface-second-parameter-name-as-data-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.5.3 GR4: "Parameter-name-1 shall be specified within
      *> this interface definition only where a class-name or an
      *> interface-name is permitted." T and U are the parameter-names
      *> of the interface, and the linkage section of its method
      *> prototype declares U a data-name. The control names the item
      *> with another word. Fails if only the first name of the USING
      *> phrase is held as a parameter-name.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISPI USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
<<     01 U PIC X.
       PROCEDURE DIVISION USING X.
       END METHOD PUT-IT.
       END INTERFACE ISPI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISPP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ISPP.
