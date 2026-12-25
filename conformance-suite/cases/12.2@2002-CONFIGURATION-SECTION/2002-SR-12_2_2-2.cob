      *>--- conformance-case
      *> id: 2002-SR-12_2_2-2
      *> rules: [2002-SR-12.2.2-2, 2014-SR-12.3.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-12_2_2-2-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.2 SR2 (Configuration section). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2644 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MINCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       ENVIRONMENT DIVISION.
<<     CONFIGURATION SECTION.
       PROCEDURE DIVISION.
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS MINCLS.
