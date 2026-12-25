*>--- conformance-case
*> id: pb1249-linkage-index-name-not-referenceable
*> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: linkage-items-of-the-operands-control
*> source-format: free
*>---
      *> §2023:13.7.3 SR4 (§2014:13.7.2 SR4, §2002:13.6.2 SR4): an item of the linkage section "may be referenced within the procedure
      *> division of that source element if, and only if, it satisfies one of the following conditions": e) "It
      *> is a condition-name or index-name associated with a data item that satisfies one of the above conditions".
      *> L-IX is the index-name of the table L-TE in the record L-T, and L-T satisfies none: it is no operand of the
      *> header and no redefinition.
      *> Fails if every index-name of the linkage section is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N3C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N3C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-T.
           05  L-TE PIC X OCCURS 3 INDEXED BY L-IX.
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           SET L-IX TO 2. *> <<
           EXIT PROGRAM.
       END PROGRAM PB1249N3C.
       END PROGRAM PB1249N3.
