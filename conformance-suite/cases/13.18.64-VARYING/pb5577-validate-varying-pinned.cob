      *>--- conformance-case
      *> id: pb5577-validate-varying-pinned
      *> rules: [GR-13.18.64.4-3, GR-13.18.64.4-4, GR-14.9.50.4-7,
      *>    2014-GR-14.9.46.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64 VARYING clause (§2002:13.16.62) where
      *> identifier-1 of the VALIDATE statement is one occurrence of a
      *> table whose entry has the clause (§2023:14.9.50.4 GR7 a: "the
      *> value of the subscript or subscripts shall specify the
      *> particular occurrence of the data item to be processed").
      *> A counter holds, for that occurrence, the value GR3 of
      *> §2023:13.18.64.4 gives it: FROM for the first occurrence and
      *> BY added for each later one (docs/conformance/4/VALIDATE.md).
      *> K is FROM 2 BY K: 2, 4, 8 for ROW(1), ROW(2), ROW(3).
      *>   - ROW(1): Q of CELL is 2, 3; no INVALID clause is true;
      *>   - ROW(2): Q is 4, 5; Q > 4 at the second occurrence of
      *>     CELL: EC-VALIDATE-RELATION;
      *>   - AMT(3) is a space, invalid on format: its default
      *>     DEF-T(K), K = 8, is moved to OUT-A: 8;
      *>   - CELL(1, 2): K = 2, Q = 3 (FROM K, then BY 1): valid;
      *>     CELL(2, 2): K = 4, Q = 5: EC-VALIDATE-RELATION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PV4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUB-I         PIC 9 VALUE 3.
       01  DEFS.
           05  DEF-T     PIC 9 OCCURS 9.
       01  REC.
           05  ROW       OCCURS 4 VARYING K FROM 2 BY K.
               10  AMT   PIC 9 DEFAULT DEF-T(K) DESTINATION OUT-A.
               10  CELL  OCCURS 2 VARYING Q FROM K.
                   15 C  PIC X INVALID WHEN Q > 4.
       01  OUT-A         PIC 9.
       01  OUT-A-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "123456789" TO DEFS
           MOVE "1ab2cd ef4gh" TO REC
           VALIDATE ROW(1)
           MOVE OUT-A TO OUT-A-E
           DISPLAY "ROW(1) " OUT-A-E
           VALIDATE ROW(2)
           MOVE OUT-A TO OUT-A-E
           DISPLAY "ROW(2) " OUT-A-E
           VALIDATE AMT(SUB-I)
           MOVE OUT-A TO OUT-A-E
           DISPLAY "AMT(3) " OUT-A-E
           VALIDATE CELL(1, 2)
           DISPLAY "CELL(1,2)"
           VALIDATE CELL(2, 2)
           DISPLAY "CELL(2,2)"
           STOP RUN.
