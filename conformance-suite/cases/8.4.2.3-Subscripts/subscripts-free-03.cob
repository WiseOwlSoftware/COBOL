*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1055-table-sort-subject-subscripts
*> rules: [SR-8.4.2.3.3-6, SR-14.9.40.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1055 — THE SUBJECT OF A TABLE SORT WRITES ONE SUBSCRIPT FOR EACH ENCLOSING TABLE AND NONE FOR ITS OWN.
      *>   cite.py --check 8.4.2.3.3 "Except as defined in Syntax rule 5, when a reference is made to a table element,
      *>     the number of subscripts shall equal the number of OCCURS clauses in the description of the table element
      *>     being referenced" -> OK §2023:8.4.2.3.3 SR3
      *>   cite.py --check 8.4.2.3.3 "As the subject of a SORT statement that references a table where the rightmost
      *>     subscript is not the word ALL" -> OK §2023:8.4.2.3.3 SR5e
      *> E lies in ROW OCCURS 2, so `SORT E(2)` and `SORT E(2, ALL)` are the legal spellings. Each statement below is
      *> refused (COBOL2097): an OMITTED outer subscript names no table to sort, a surplus one names an element, and a
      *> table that lies in no other table takes none (ROW(1) would be one element of ROW, not the table).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1055NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROW OCCURS 2.
             10 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SORT E ASCENDING
           SORT E(1, 2) ASCENDING
           SORT E(1, 2, 3) ASCENDING
           SORT ROW(1) ASCENDING
           STOP RUN.
*>--- test
*> id: pb1055_table_sort_nested_subject
*> rules: [SR-8.4.2.3.3-6, SR-14.9.40.3-13, GR-14.9.40.4-18, GR-14.9.40.4-24, FMT-14.9.40.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1055 — THE SUBJECT OF A FORMAT-2 TABLE SORT THAT LIES INSIDE ANOTHER TABLE.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.3 "Data-name-2 shall have an OCCURS clause in its data description entry.
      *>     Subscripting shall be specified in accordance with 8.4.2.3, Subscripts." -> OK §2023:14.9.40.3 SR13
      *>   cite.py --check 8.4.2.3.3 "As the subject of a SORT statement that references a table where the rightmost
      *>     subscript is not the word ALL. If the rightmost subscript is the word ALL, the number of subscripts is
      *>     equal to one less than the number of OCCURS clauses in the description of the table element being
      *>     referenced." -> OK §2023:8.4.2.3.3 SR5e
      *>   cite.py --check 8.4.2.3.3 "as the rightmost or only subscript of a table in the table format of a SORT
      *>     statement. This is equivalent to omitting the rightmost or only subscript in this context." -> OK
      *>     §2023:8.4.2.3.3 SR6
      *> So the subject names the table to sort by one subscript for each ENCLOSING table, written outermost first and
      *> none for the sorted level, which a rightmost ALL may stand for: SORT E(2) over E inside ROW OCCURS 2 sorts
      *> the E of ROW(2) and nothing else. (kb/Work PB1055: the statement used to bind to a deferral that aborted the
      *> run unit, and the written subscripts were never read.)
      *> The Format-2 SORT is a COBOL-2002 introduction; negative/w70c-pb1174-table-sort-below-2002 pins its refusal
      *> at 85, and negative/pb1055-table-sort-subject-subscripts the subscripts' own rule.
      *>
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   1  T = "CBAFED" (ROW(1) = CBA, ROW(2) = FED), SORT E(2) ASCENDING       -> CBADEF (ROW 2 only)
      *>   2  SORT E(1, ALL) ASCENDING                                              -> ABCDEF (ROW 1 only; ALL = omitted)
      *>   3  I = 2, SORT E(I) DESCENDING                                           -> ABCFED (the subscript is a data-name)
      *>   4  group elements EN (K PIC 9, V PIC X) in BLK OCCURS 2, "3a1b2c" and "9z8y7x":
      *>        SORT EN(2) ASCENDING KEY K  -> BLK(1) untouched, BLK(2) = 7x8y9z    -> 3a1b2c7x8y9z
      *>   5  three levels P / Q / R holding "DCBAHGFE":
      *>        SORT R(2, 1) ASCENDING     -> P(2) Q(1) "HG" becomes "GH"           -> DCBAGHFE
      *>        SORT R(1, 2, ALL) ASCENDING -> P(1) Q(2) "BA" becomes "AB"          -> DCABGHFE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1055NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROW OCCURS 2.
             10 E PIC X OCCURS 3.
       01 I PIC 9 VALUE 2.
       01 G.
          05 BLK OCCURS 2.
             10 EN OCCURS 3.
                15 K PIC 9.
                15 V PIC X.
       01 C3.
          05 P OCCURS 2.
             10 Q OCCURS 2.
                15 R PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "CBAFED" TO T
           SORT E(2) ASCENDING
           DISPLAY "1 " T
           SORT E(1, ALL) ASCENDING
           DISPLAY "2 " T
           SORT E(I) DESCENDING
           DISPLAY "3 " T
           MOVE "3a1b2c" TO BLK(1)
           MOVE "9z8y7x" TO BLK(2)
           SORT EN(2) ASCENDING KEY K
           DISPLAY "4 " BLK(1) BLK(2)
           MOVE "DCBAHGFE" TO C3
           SORT R(2, 1) ASCENDING
           DISPLAY "5a " C3
           SORT R(1, 2, ALL) ASCENDING
           DISPLAY "5b " C3
           GOBACK.
END PROGRAM PB1055NS.
*>--- test
*> id: pb1474-present-when-subscripted-by-line-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: PRESENT WHEN TE(LINE-COUNTER) = 1 (COBOL-2002); reported by 13.15.3 SR16 (COBOL1559).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474PRESENTWHENSUBSCRIPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474PRESENTWHENSUBSCRIPT.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'P' PRESENT WHEN TE(LINE-COUNTER)
           = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1474-present-when-subscripted-by-page-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: PRESENT WHEN TE(PAGE-COUNTER) = 1 (COBOL-2002). 13.15.3 SR16 also refuses every reference to PAGE-COUNTER in the condition
      *> ("Condition-1 shall not reference any sum counter, LINE-COUNTER, PAGE-COUNTER, or other report section data item."), subscript or not;
      *> cite.py: OK  13.15.3 16)   It is that rule (COBOL1559) that reports it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474PRESENTWHENSUBSCRIPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474PRESENTWHENSUBSCRIPT.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'P' PRESENT WHEN TE(PAGE-COUNTER)
           = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1474-source-expression-subscripted-by-page-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: SOURCE TE(PAGE-COUNTER) + 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474SOURCEEXPRESSIONSUBS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474SOURCEEXPRESSIONSUBS.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE TE(PAGE-COUNTER) + 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1474-source-subscripted-by-line-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: SOURCE TE(LINE-COUNTER).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474SOURCESUBSCRIPTEDBYL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474SOURCESUBSCRIPTEDBYL.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE TE(LINE-COUNTER).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1474-sum-addend-subscripted-by-line-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: SUM TE(LINE-COUNTER).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474SUMADDENDSUBSCRIPTED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474SUMADDENDSUBSCRIPTED.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SUM TE(LINE-COUNTER).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1474-sum-addend-subscripted-by-sum-counter
*> rules: [SR-8.4.2.3.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1474 - ISO 8.4.2.3.3 SR8: "In the report section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used as a subscript."
      *> cite.py: OK  8.4.2.3.3 8)  (Syntax rules)
      *> Here: SUM TE(DSUM), DSUM a sum counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1474SUMADDENDSUBSCRIPTED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1474SUMADDENDSUBSCRIPTED.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  DSUM COLUMN 1 PIC 99 SUM WK.
           03  COLUMN 5 PIC 99 SUM TE(DSUM).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
