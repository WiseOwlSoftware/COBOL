*>--- conformance-case
*> id: default-on-message-tag-item
*> rules: [SR-13.18.17.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: default-on-message-tag-item-ok
*> requires: [A.3-4, A.4.14]
*> source-format: free
*>---
      *> §2023:13.18.17.3 SR1: "The subject of the entry shall not be of
      *> class index, message-tag, object, or pointer." (§2002:13.16.16.2
      *> SR1 and §2014:13.18.17.2 SR1 name index, object and pointer.)
      *> DEFAULT NONE names no sending operand, so the rule on a MOVE from
      *> the operand is not in play.
      *> This leg: the subject is of class message-tag, which COBOL 2023
      *> adds.
IDENTIFICATION DIVISION.
PROGRAM-ID. DEFMES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M USAGE MESSAGE-TAG DEFAULT NONE. *> <<
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
