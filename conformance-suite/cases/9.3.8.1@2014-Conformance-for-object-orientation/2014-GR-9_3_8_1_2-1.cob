      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-1
      *> rules: [2014-GR-9.3.8.1.2-1, 2002-GR-9.3.7.1.2-1,
      *>    GR-9.3.8.2.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: 2014-GR-9_3_8_1_2-1-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR1: for every method of interface-2 there is
      *> one in interface-1 "with the same name taking the same number
      *> of parameters". The overridden method has two parameters and
      *> the one that overrides it, on whose paragraph the mark stands,
      *> has one (§2002:11.6.2 SR9). The control has two in both.
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       01 Q PIC X.
       PROCEDURE DIVISION USING P Q.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       01 Q PIC X.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16CT.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM S16CT.
