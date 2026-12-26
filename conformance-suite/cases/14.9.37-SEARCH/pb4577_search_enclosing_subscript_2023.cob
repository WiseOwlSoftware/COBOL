      *>--- conformance-case
      *> id: pb4577_search_enclosing_subscript_2023
      *> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3, SR-14.9.37.3-9,
      *>    GR-14.9.37.4-5, FMT-8.4.2.3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB4609 (PB4577) - SEARCH identifier-1 written WITH the subscript of the table that encloses it, a COBOL-2023
      *> permission (construct search-identifier-1-enclosing-subscript-2023). ISO/IEC 1989:2023 14.9.37.3 SR2 (cite.py
      *> --check 14.9.37.3 "identifier-1 shall not be subscripted at the level for which the SEARCH is applicable" -> OK 2))
      *> bans the SEARCHED level's subscript alone, and SR3 (cite.py --check 14.9.37.3 "Identifier-1 may be contained within
      *> one or more other tables, for which the subscripting is still required" -> OK 3)) keeps the enclosing tables'. The 2002
      *> and 2014 texts (§2002:14.8.34.2 SR1, §2014:14.9.34.2 SR1) say "Identifier-1 shall not be subscripted or
      *> reference modified", so the form is refused below 2023 (conformance wiseowl/diagnostics pb4577-*-below-2023).
      *> The table is G (2) of H (3), the digits 1 2 3 and 7 8 9 in storage order. GI is 2, so H (GI) is the second row,
      *> 7 8 9, and the search varies HI from its starting value 1 (14.9.37.4 GR1):
      *>   SEARCH H (GI) WHEN H (GI, HI) > 7        - HI 1 holds 7 (no), HI 2 holds 8: FOUND 8.
      *>   SEARCH H (GI) WHEN H (GI, HI) > 9        - no occurrence qualifies: AT END, NOT FOUND.
      *>   SEARCH ALL H (GI) WHEN H (GI, HI) = 9    - the row is ascending (ASCENDING KEY IS H); the key 9 is found: FOUND 9.
      *> Leg that can fail: the enclosing subscript dropped (the search then runs over the first row, 1 2 3, and prints
      *> NOT FOUND for the first search), or SEARCH ALL refused.
      *> Two enclosing tables: X (2, 1) is 3 4 5, X (2, 2) is 4 5 6 (storage order 123 234 345 456). 5 is the third
      *> occurrence of the first, 6 is only in the second. Fails if one outer subscript only is taken.
      *> CT is 1 2 3 and 4 5 6. CK-FIVE (CI, CX) needs the subscript of the enclosing table beside the first index-name
      *> (SR9, "along with any subscripts required to uniquely identify the condition-name"): CI 2 finds the
      *> second occurrence, CI 1 none. Fails if one subscript only is accepted, or the first one is not applied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES ASCENDING KEY IS H
                   INDEXED BY HI.
       01  H-E1 PIC X.
       01  D3.
           05  A OCCURS 2 TIMES INDEXED BY AI.
               10  B OCCURS 2 TIMES INDEXED BY BI.
                   15  X PIC 9 OCCURS 3 TIMES ASCENDING KEY IS X
                       INDEXED BY XI.
       01  CT.
           05  CG OCCURS 2 TIMES INDEXED BY CI.
               10  CE OCCURS 3 TIMES ASCENDING KEY IS CK
                   INDEXED BY CX.
                   15  CK PIC 9.
                       88  CK-FIVE VALUE 5.
       01  POS PIC 9.
       01  POS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SET HI TO 1.
           SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 7
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           SET HI TO 1.
           SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 9
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           SEARCH ALL H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = 9
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           MOVE "123234345456" TO D3.
           SET AI TO 2.
           SET BI TO 1.
           SET XI TO 1.
           SEARCH X (AI, BI)
               AT END DISPLAY "NO 5"
               WHEN X (AI, BI, XI) = 5
                   SET POS TO XI
                   MOVE POS TO POS-E
                   DISPLAY "5 AT " POS-E
           END-SEARCH.
           SET XI TO 1.
           SEARCH X (AI, BI)
               AT END DISPLAY "NO 6"
               WHEN X (AI, BI, XI) = 6 DISPLAY "A 6"
           END-SEARCH.
           SEARCH ALL X (AI, BI)
               AT END DISPLAY "ALL NO 5"
               WHEN X (AI, BI, XI) = 5
                   SET POS TO XI
                   MOVE POS TO POS-E
                   DISPLAY "ALL 5 AT " POS-E
           END-SEARCH.
           SEARCH ALL X (AI, BI)
               AT END DISPLAY "ALL NO 6"
               WHEN X (AI, BI, XI) = 6 DISPLAY "ALL A 6"
           END-SEARCH.
           MOVE "123456" TO CT.
           SET CI TO 2.
           SEARCH ALL CE (CI)
               AT END DISPLAY "NO FIVE"
               WHEN CK-FIVE (CI, CX)
                   SET POS TO CX
                   MOVE POS TO POS-E
                   DISPLAY "FIVE AT " POS-E
           END-SEARCH.
           SET CI TO 1.
           SEARCH ALL CE (CI)
               AT END DISPLAY "NO FIVE"
               WHEN CK-FIVE (CI, CX)
                   SET POS TO CX
                   MOVE POS TO POS-E
                   DISPLAY "FIVE AT " POS-E
           END-SEARCH.
           STOP RUN.
