      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> requires: [A.4.5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-7-control
      *>---
      *> §2014:8.4.2.11.2 SR7: "Identifier-1 shall not reference a
      *> dynamic-length elementary item". D1 is a level 1 item, so no
      *> other restriction of the rule forbids the text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC X DYNAMIC LENGTH.
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF D1
           STOP RUN.
       END PROGRAM PSR7A.
