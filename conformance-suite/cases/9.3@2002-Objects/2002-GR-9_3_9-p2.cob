      *>--- conformance-case
      *> id: 2002-GR-9_3_9-p2
      *> rules: [2002-GR-9.3.9-p2, 2014-GR-9.3.9-p2, 2014-SR-9.3.9-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.9 p2 (Objects). A refusal: the rule forbids line 25
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1639 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BASE-ITEM PIC X(4) VALUE "BASE".
       END OBJECT.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SUB-ITEM PIC X(4) VALUE "SUB ".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY BASE-ITEM.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS SUBCLS.
