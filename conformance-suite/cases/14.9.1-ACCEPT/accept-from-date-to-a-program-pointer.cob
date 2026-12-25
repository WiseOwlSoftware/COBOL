      *>--- conformance-case
      *> id: accept-from-date-to-a-program-pointer
      *> rules: [2002-SR-14.8.1.2-3, 2014-SR-14.9.1.2-3,
      *>    SR-14.9.1.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-accept-operands-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.3 SR3: "Identifier-2 shall not reference a data
      *> item of class alphabetic, boolean, index, message-tag, object,
      *> or pointer." (The 2014 and 2002 ACCEPT statements list the
      *> same classes without message-tag.) The temporal ACCEPT
      *> transfers by the MOVE rules, which do not take these items
      *> either; no program can break this rule alone. PP is a
      *> program-pointer, which is of class pointer as a data-pointer
      *> is. Fails if the marked line is accepted in silence, as by a
      *> compiler that knows only USAGE POINTER in this rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACM.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPT OPERANDS"
           GOBACK.
       END PROGRAM S14ACM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
           05 F1 PIC 9(4).
       01 V TYPE TPT.
       01 N PIC 9(8).
       01 IX USAGE INDEX.
       01 OB USAGE OBJECT REFERENCE.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 AL PIC A(8).
       01 BO PIC 1(8).
       PROCEDURE DIVISION.
       P1.
           ACCEPT N.
       P2.
<<         ACCEPT PP FROM DATE YYYYMMDD.
       END PROGRAM S14ACS.
