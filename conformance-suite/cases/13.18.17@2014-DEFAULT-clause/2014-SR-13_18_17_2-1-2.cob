      *>--- conformance-case
      *> id: 2014-SR-13_18_17_2-1-2
      *> rules: [SR-13.18.17.3-1, 2014-SR-13.18.17.2-1,
      *>    2002-SR-13.16.16.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_17_2-1-2-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.17.3 SR1: "The subject of the entry shall not be of
      *> class index, message-tag, object, or pointer." (§2002:13.16.16.2
      *> SR1 and §2014:13.18.17.2 SR1 name index, object and pointer.)
      *> DEFAULT NONE names no sending operand, so the rule on a MOVE from
      *> the operand is not in play.
      *> This leg: the subject is of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFSR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 SUBJ USAGE OBJECT REFERENCE DEFAULT NONE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
