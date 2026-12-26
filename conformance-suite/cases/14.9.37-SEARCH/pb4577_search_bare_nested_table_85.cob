      *>--- conformance-case
      *> id: pb4577_search_bare_nested_table_85
      *> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3, 1985-SR-VI.6.22.3-4,
      *>    2002-SR-13.16.36.2-4, 2002-SR-14.8.34.2-7,
      *>    2014-SR-14.9.34.2-7, 2014-SR-13.18.38.2-4,
      *>    2002-FMT-8.4.1.2.1, 2014-FMT-8.4.1.2.1,
      *>    2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB4577 - the spelling of a nested table's SEARCH that is legal at EVERY edition: identifier-1 BARE. The
      *> 2002 and 2014 texts (§2002:14.8.34.2 SR1, §2014:14.9.34.2 SR1) say "Identifier-1 shall not be subscripted or reference modified", which
      *> this satisfies; COBOL-2023 also admits the enclosing tables' subscripts (pb4577_search_enclosing_subscript_2023).
      *> ISO/IEC 1989:2023 14.9.37.4 GR1 (cite.py --check 14.9.37.4 "The subscript that is used to determine the occurrence
      *> of each superordinate table to search is specified by the user in the WHEN phrases" -> OK) puts the enclosing
      *> occurrence in the WHEN phrases, so GI (2) selects the second row 7 8 9 through H (GI, HI), exactly as the subscripted
      *> spelling would, and the answers are the same as that golden's:
      *>   SEARCH H WHEN H (GI, HI) > 7           - FOUND 8.
      *>   SEARCH ALL H WHEN H (GI, HI) = 9       - FOUND 9.
      *> This is the form the CCVS-85 suite writes (NC233A: SEARCH ALL GRP2-ENTRY ... WHEN SEC (IDX-1, IDX-2)).
      *> CT is 1 2 3 and 4 5 6. CK-FIVE (CI, CX) needs the subscript of the enclosing table beside the first index-name
      *> (§2002:14.8.34.2 SR7, "along with any subscripts required to uniquely identify the condition-name"): CI 2 finds the
      *> second occurrence, CI 1 none. Fails if one subscript only is accepted, or the first one is not applied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES ASCENDING KEY IS H
                   INDEXED BY HI.
       01  H-E1 PIC X.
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
           SEARCH H
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 7
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           SEARCH ALL H
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = 9
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           MOVE "123456" TO CT.
           SET CI TO 2.
           SEARCH ALL CE
               AT END DISPLAY "NO FIVE"
               WHEN CK-FIVE (CI, CX)
                   SET POS TO CX
                   MOVE POS TO POS-E
                   DISPLAY "FIVE AT " POS-E
           END-SEARCH.
           SET CI TO 1.
           SEARCH ALL CE
               AT END DISPLAY "NO FIVE"
               WHEN CK-FIVE (CI, CX)
                   SET POS TO CX
                   MOVE POS TO POS-E
                   DISPLAY "FIVE AT " POS-E
           END-SEARCH.
           STOP RUN.
