      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c04-bwz-not-numeric-operand
      *> rules: [GR-8.5.2.12-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.2.12 GR1 — a numeric PICTURE with BLANK WHEN ZERO is
      *>   NOT a numeric data item, so it is no arithmetic operand.
      *> cite.py --check 8.5.2.12 "An elementary data item described as
      *>   numeric by its PICTURE character-string and not described
      *>   with a BLANK WHEN ZERO clause" -> OK §2023:8.5.2.12 GR1
      *> cite.py --check 8.5.2.13 "A data item described as numeric by
      *>   its PICTURE character-string and described with a BLANK WHEN
      *>   ZERO clause" -> OK §2023:8.5.2.13 GR2
      *> cite.py --check 8.8.1.1 "An arithmetic expression may be an
      *>   identifier referencing a numeric data item" -> OK §2023:8.8.1.1
      *> B is category numeric-edited, not numeric, so "B + 1" is not
      *> an arithmetic expression 8.8.1.1 admits.
      *> COBOL0844 = arithmetic-expression operand not numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(3) BLANK WHEN ZERO.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO B.
           COMPUTE R = B + 1.
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: l1c04_numeric_category_bwz
      *> rules: [GR-8.5.2.12-1]
      *> accept: [85]
      *>---
      *> ISO §2023:8.5.2.12 GR1 — numeric PICTURE is category numeric only
      *>   WITHOUT BLANK WHEN ZERO; with it the item is numeric-edited.
      *> cite.py --check 8.5.2.12 "An elementary data item described as
      *>   numeric by its PICTURE character-string and not described
      *>   with a BLANK WHEN ZERO clause" -> OK §2023:8.5.2.12 GR1
      *> cite.py --check 8.5.2.13 "A data item described as numeric by
      *>   its PICTURE character-string and described with a BLANK WHEN
      *>   ZERO clause" -> OK §2023:8.5.2.13 GR2
      *> The observable: INITIALIZE REPLACING selects receivers by
      *> CATEGORY -
      *> cite.py --check 14.9.20.4 "The keywords in category-name
      *>   correspond to a category of data as specified in 8.5.2"
      *>   -> OK §2023:14.9.20.4 GR2
      *> cite.py --check 14.9.20.4 "The REPLACING phrase is specified
      *>   and the category of the elementary data item is one of the
      *>   categories specified in the REPLACING phrase"
      *>   -> OK §2023:14.9.20.4 GR5c 2.
      *> and an item that is not a receiving-operand is not moved to.
      *> N is PIC 9(3) (category numeric by 8.5.2.12 1)); B is PIC 9(3)
      *> BLANK WHEN ZERO (category numeric-edited by 8.5.2.13 2)).
      *> Both start at 42 (MOVE 42 -> "042").
      *>   "1 N=  7 B=042" INITIALIZE G REPLACING NUMERIC DATA BY 7:
      *>                   only N is category numeric -> 7; B untouched.
      *>   "2 N=  7 B=005" INITIALIZE G REPLACING NUMERIC-EDITED DATA
      *>                   BY 5: only B -> 5 (no zero, so not blanked).
      *>   "3 N=  8"       ADD 1 TO N - a numeric data item operand.
      *> The refusal of B as an arithmetic operand (the exclusion arm as
      *> a rejection) is negative/l1c04-bwz-not-numeric-operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
          05 B PIC 9(3) BLANK WHEN ZERO.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 42 TO N.
           MOVE 42 TO B.
           INITIALIZE G REPLACING NUMERIC DATA BY 7.
           MOVE N TO N-E
           DISPLAY "1 N=" N-E " B=" B.
           INITIALIZE G REPLACING NUMERIC-EDITED DATA BY 5.
           MOVE N TO N-E
           DISPLAY "2 N=" N-E " B=" B.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "3 N=" N-E.
           EXIT PROGRAM.
       END PROGRAM L1C04H.
      *>--- test
      *> id: pb1401_computed_numeric_numeric
      *> rules: [GR-8.5.2.12-3, GR-8.5.2.12-4, GR-8.5.2.12-5, GR-8.5.2.12-6, GR-8.5.2.12-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1401 / PB1466 - NUMERIC over a COMPUTED category-numeric operand, at the edition
      *> that introduced the operands (the 2014 alternatives are pinned by
      *> 2014/pb1401_computed_numeric_class). ISO 1989:2023 8.5.2.12 items 3-7 make LINAGE-COUNTER,
      *> LINE-COUNTER, PAGE-COUNTER and every numeric / integer function a data item of category
      *> numeric, so 8.8.4.4.3 SR8 admits them and 8.8.4.4.4 GR3 n) 1. - not n) 2.'s all-digits
      *> test of their TEXT - decides: "the content ... consists entirely of a valid representation
      *> for the usage" (n) 1. c.). A register or a function result IS a value its carrier holds,
      *> so every NUMERIC leg is TRUE and every NOT NUMERIC leg FALSE. Before the fix the register
      *> legs threw NotImplemented at run time ("computed expression in a string context") and
      *> NUMVAL("1.5") / INTEGER(-5.5) answered FALSE on the text "1.5" / "-6". UPPER-CASE is an
      *> ALPHANUMERIC function, so n) 2. still decides it: "12" is all digits - TRUE, "1A" - FALSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1401NUM85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "pb1401-85-linage.tmp".
           SELECT RFILE ASSIGN TO "pb1401-85-report.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD PFILE LINAGE IS 10 LINES.
       01 PR PIC X(10).
       FD RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3)V9 VALUE -5.5.
       01 W-A PIC X VALUE "A".
       REPORT SECTION.
       RD RPT PAGE LIMIT IS 20 LINES FIRST DETAIL 1.
       01 D-1 TYPE DETAIL.
          02 LINE 1 COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT PFILE RFILE.
           WRITE PR FROM W-A
           IF LINAGE-COUNTER IS NUMERIC
               DISPLAY "L-NUM T" ELSE DISPLAY "L-NUM F" END-IF
           IF LINAGE-COUNTER IS NOT NUMERIC
               DISPLAY "L-NOTNUM T" ELSE DISPLAY "L-NOTNUM F" END-IF
           INITIATE RPT
           IF PAGE-COUNTER IS NUMERIC
               DISPLAY "P-NUM T" ELSE DISPLAY "P-NUM F" END-IF
           IF LINE-COUNTER IS NOT NUMERIC
               DISPLAY "LC-NOTNUM T" ELSE DISPLAY "LC-NOTNUM F" END-IF
           TERMINATE RPT
           CLOSE PFILE RFILE
           IF FUNCTION NUMVAL("1.5") IS NUMERIC
               DISPLAY "NV-NUM T" ELSE DISPLAY "NV-NUM F" END-IF
           IF FUNCTION INTEGER(N) IS NUMERIC
               DISPLAY "INT-NUM T" ELSE DISPLAY "INT-NUM F" END-IF
           IF FUNCTION SQRT(4) IS NOT NUMERIC
               DISPLAY "SQ-NOTNUM T" ELSE DISPLAY "SQ-NOTNUM F" END-IF
           IF FUNCTION UPPER-CASE("12") IS NUMERIC
               DISPLAY "UC-12 T" ELSE DISPLAY "UC-12 F" END-IF
           IF FUNCTION UPPER-CASE("1a") IS NUMERIC
               DISPLAY "UC-1A T" ELSE DISPLAY "UC-1A F" END-IF
           GOBACK.
       END PROGRAM PB1401NUM85.
