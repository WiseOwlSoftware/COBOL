      *>--- conformance-case
      *> id: 2002-SR-A-p3
      *> rules: [2002-SR-A-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p3 (?). A refusal: the rule forbids line 6 of the
      *> program below, and WiseOwl refuses it at 2002 with COBOL6169
      *> there; a compiler that accepts it fails. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. COMMFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
       COMMUNICATION SECTION.
       PROCEDURE DIVISION RETURNING RES.
           MOVE "A" TO RES.
           EXIT FUNCTION.
       END FUNCTION COMMFN.
