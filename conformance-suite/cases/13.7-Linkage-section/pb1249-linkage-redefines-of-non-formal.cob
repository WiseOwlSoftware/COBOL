*>--- conformance-case
*> id: pb1249-linkage-redefines-of-non-formal
*> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: linkage-items-of-the-operands-control
*> source-format: free
*>---
      *> §2023:13.7.3 SR4 (§2014:13.7.2 SR4, §2002:13.6.2 SR4): an item of the linkage section "may be referenced within the procedure
      *> division of that source element if, and only if, it satisfies one of the following conditions": c) "It
      *> is defined with a REDEFINES or RENAMES clause, the object of which satisfies one of the above conditions".
      *> L-ZR redefines L-Z, and L-Z satisfies none: it is no operand of the header and not subordinate to one.
      *> Fails if every item with a REDEFINES clause is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N4C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N4C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC X(4).
       01  L-ZR    REDEFINES L-Z PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           DISPLAY L-ZR. *> <<
           EXIT PROGRAM.
       END PROGRAM PB1249N4C.
       END PROGRAM PB1249N4.
