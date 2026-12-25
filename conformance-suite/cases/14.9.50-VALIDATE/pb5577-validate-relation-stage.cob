      *>--- conformance-case
      *> id: pb5577-validate-relation-stage
      *> rules: [GR-14.9.50.4-5, GR-14.9.50.4-6, GR-13.18.31.4-1,
      *>    GR-13.18.31.4-2, GR-13.18.31.4-3, FMT-13.18.31.2,
      *>    2014-DOC-A.4.13-4, 2014-GR-13.18.31.3-1,
      *>    2014-GR-13.18.31.3-2, 2014-GR-14.9.46.3-5,
      *>    2014-GR-14.9.46.3-4, 2014-GR-14.9.46.3-6,
      *>    GR-14.6.13.1.6-T13.159, 2002-GR-13.16.29.3-1,
      *>    2002-FMT-13.14.1, FMT-13.16.2, 2002-GR-14.8.46.3-6,
      *>    2002-GR-13.16.29.3-2, 2002-GR-14.5.12.1.5-T14.123,
      *>    2014-GR-14.6.12.1.5-T14.134, GR-14.9.50.4-4, DOC-A.4.14-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46), its relation
      *> validation stage: the INVALID clause (§2023:13.18.31). TRACE4
      *> displays its argument and returns 1, so each "TRACE4(x) = 0"
      *> condition is false and the output records which relation
      *> checks ran, and in what order.
      *>   - a subordinate is checked before its group
      *>     (§2023:14.9.50.4 GR6d): A, B, then G;
      *>   - several INVALID clauses act as one condition joined by OR
      *>     (GR6d): C is invalid on relation when LIMIT-FLAG is "X"
      *>     or "Y";
      *>   - the clause takes effect only while the indicator is still
      *>     valid (§2023:13.18.31.4 GR2; §2023:14.9.50.4 GR5: "a
      *>     data item that is invalid on content does not undergo a
      *>     relation check"): B, invalid on format in run 3, is not
      *>     checked;
      *>   - G's own indicator stays valid when C is invalid, so G is
      *>     still checked (§2023:13.18.31.4 GR2).
      *> Run 1: all valid, no exception. Run 2: C invalid on relation
      *> by its second INVALID clause, EC-VALIDATE-RELATION. Run 3: B
      *> invalid on format, B not checked, EC-VALIDATE-FORMAT. Run 4: C
      *> invalid on relation by its first INVALID clause alone: the
      *> same as run 2, where a compiler that keeps only the last
      *> clause of an entry finds C valid.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE4.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LIMIT-FLAG    PIC X VALUE "N".
       01  G INVALID WHEN FUNCTION TRACE4("G") = 0.
           05  A         PIC X VALUE "A"
                         INVALID WHEN FUNCTION TRACE4("A") = 0.
           05  B         PIC 9 VALUE 1
                         INVALID WHEN FUNCTION TRACE4("B") = 0.
           05  C         PIC X VALUE "C"
                         INVALID WHEN LIMIT-FLAG = "X"
                         INVALID WHEN LIMIT-FLAG = "Y".
       01  G-X REDEFINES G PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           VALIDATE G
           DISPLAY "2 relation"
           MOVE "Y" TO LIMIT-FLAG
           VALIDATE G
           DISPLAY "3 format"
           MOVE "N" TO LIMIT-FLAG
           MOVE "AXC" TO G-X
           VALIDATE G
           DISPLAY "4 first clause"
           MOVE "X" TO LIMIT-FLAG
           MOVE "A1C" TO G-X
           VALIDATE G
           STOP RUN.
       END PROGRAM PB5577R.
