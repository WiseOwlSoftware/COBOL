*>--- conformance-case
*> id: pb1249-linkage-condition-name-not-referenceable
*> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: linkage-items-of-the-operands-control
*> source-format: free
*>---
      *> §2023:13.7.3 SR4 (§2014:13.7.2 SR4, §2002:13.6.2 SR4): an item of the linkage section "may be referenced within the procedure
      *> division of that source element if, and only if, it satisfies one of the following conditions": e) "It
      *> is a condition-name or index-name associated with a data item that satisfies one of the above conditions".
      *> L-Z-ON is a condition-name of L-Z, and L-Z satisfies none: it is no operand of the header, not subordinate to
      *> one, and no redefinition.
      *> Fails if every condition-name of the linkage section is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N2C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N2C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC 9(4).
           88  L-Z-ON VALUE 1.
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           IF L-Z-ON DISPLAY "ON". *> <<
           EXIT PROGRAM.
       END PROGRAM PB1249N2C.
       END PROGRAM PB1249N2.
