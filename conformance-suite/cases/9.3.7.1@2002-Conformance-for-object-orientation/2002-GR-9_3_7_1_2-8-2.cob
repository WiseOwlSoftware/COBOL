      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-8-2
      *> rules: [2002-GR-9.3.7.1.2-8, 2014-GR-9.3.8.1.2-8,
      *>    GR-9.3.8.2.3-8]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: 2002-GR-9_3_7_1_2-8-2-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR8 (Conformance for object orientation). A
      *> refusal: the rule forbids the marked line of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL0841 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2002 w1 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P.
       END METHOD SHOW.
       END INTERFACE I.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I.
       PROCEDURE DIVISION.
<<     METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY "SHOW CALLED"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE I.
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING O
           INVOKE O "SHOW" USING BY REFERENCE W
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
