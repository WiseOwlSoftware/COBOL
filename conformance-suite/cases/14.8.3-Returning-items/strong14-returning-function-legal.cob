      *>--- conformance-case
      *> id: strong14-returning-function-legal
      *> rules: [SR-14.8.3.1-p1, 2014-SR-14.8.2-p1,
      *>    2002-SR-14.7.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.1: "A returning item shall be specified in the
      *> activating statement if and only if a returning item is
      *> specified in the procedure division header of the activated
      *> element. A returning item is implicitly specified in the
      *> activating element when a function or inline method invocation
      *> is referenced." (The 2014 and 2002 texts are the same.) The
      *> function has a returning item and the reference to it, which
      *> names none, receives its value. Fails if the reference is
      *> refused or the value is not the one the function returns.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14RFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X(3).
       PROCEDURE DIVISION RETURNING RV.
       F1.
           MOVE "SEV" TO RV.
       END FUNCTION S14RFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14RFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION S14RFN TO R
           DISPLAY R
           GOBACK.
       END PROGRAM S14RFM.
