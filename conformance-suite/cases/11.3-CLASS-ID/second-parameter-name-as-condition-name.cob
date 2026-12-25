      *>--- conformance-case
      *> id: second-parameter-name-as-condition-name
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    where the source text of the definition may write the word"}
      *> control: second-parameter-name-as-condition-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.2.3 GR6 (§2014:11.3.3 GR6): "Parameter-name-1 may be
      *> specified within this class definition only where a class-name
      *> or an interface-name is permitted." (§2023:11.3.4 GR6 says
      *> object-class-name.) P2 is the second parameter-name of the
      *> USING phrase, and the level 88 entry declares it a
      *> condition-name. Fails if only the first name of the phrase is
      *> entered as a parameter-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPNM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM SPNM.
       IDENTIFICATION DIVISION.
       CLASS-ID. SPNC USING P1 P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1
           CLASS P2.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
<<        88 P2 VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SPNC.
