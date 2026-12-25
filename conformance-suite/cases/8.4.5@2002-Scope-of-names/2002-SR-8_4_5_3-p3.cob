      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p3
      *> rules: [2002-SR-8.4.5.3-p3, SR-8.4.6.4-p3, 2014-SR-8.4.5.3-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_3-p3-control
      *>---
      *> §2002:8.4.5.3 p3 (Scope of names). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0813 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 OBJ-REF USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PROG.
