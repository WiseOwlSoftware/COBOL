      *>--- conformance-case
      *> id: linkage-renames-of-non-formal
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: linkage-renames-of-non-formal-control
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR4 (§2014:13.7.2 SR4, §2002:13.6.2 SR4): an item
      *> of the linkage section "may be referenced within the procedure
      *> division of that source element if, and only if, it satisfies
      *> one of the following conditions": c) "It is defined with a
      *> REDEFINES or RENAMES clause, the object of which satisfies one
      *> of the above conditions." L-ZR renames items of L-Z, and L-Z
      *> satisfies none: it is no operand of the header.
      *> Fails if every item with a RENAMES clause is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420LRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M420LRNC" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420LRNC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(4).
       01  L-Z.
           05  L-Z1 PIC X(2).
           05  L-Z2 PIC X(2).
       66  L-ZR RENAMES L-Z1 THRU L-Z2.
       PROCEDURE DIVISION USING L-A.
       SUB-P.
<<         DISPLAY L-ZR.
           EXIT PROGRAM.
       END PROGRAM M420LRNC.
       END PROGRAM M420LRN.
