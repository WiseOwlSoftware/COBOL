*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: w59_numeric_category_usages
*> rules: [GR-8.5.2.12-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:8.5.2.12 GR2 (kb/Work R43 / PB579, the LIVE part of GR-8.5.2.12-2): an elementary data item
      *> described with one of the usages "binary-char, binary-short, binary-long, binary-double, float-short,
      *> float-long, float-extended, float-binary-32, float-binary-64, float-binary-128, float-decimal-16, or
      *> float-decimal-34" is of CATEGORY NUMERIC. FLOAT-BINARY-128 and FLOAT-DECIMAL-16/-34 are not provided
      *> (Annex A.3 items 17 and 19, refused COBOL1564 — R43 item 2 records them as the declined part), so
      *> this program holds the nine provided usages to the category, through three consumers that admit ONLY
      *> numeric operands:
      *>  - an ADD with every item as an addend (§2023:14.9.2.3 SR2: "Identifier-1 and identifier-2 shall reference
      *>    numeric data items") — the sum of 1 .. 9 is 45;
      *>  - the NUMERIC class condition, which for a numeric-category item tests the content: each item holds a
      *>    valid value, so each answers true (nine Ys);
      *>  - FUNCTION MAX over all nine, whose type table admits integer and numeric arguments: 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59NUMCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC  USAGE BINARY-CHAR   VALUE 1.
       01 BS  USAGE BINARY-SHORT  VALUE 2.
       01 BL  USAGE BINARY-LONG   VALUE 3.
       01 BD  USAGE BINARY-DOUBLE VALUE 4.
       01 FS  USAGE FLOAT-SHORT   VALUE 5.
       01 FL  USAGE FLOAT-LONG    VALUE 6.
       01 FE  USAGE FLOAT-EXTENDED VALUE 7.
       01 F32 USAGE FLOAT-BINARY-32 VALUE 8.
       01 F64 USAGE FLOAT-BINARY-64 VALUE 9.
       01 WS-SUM PIC 9(3) VALUE 0.
       01 WS-MAX PIC 9(3).
       01 WS-FLAGS PIC X(9) VALUE SPACES.
       PROCEDURE DIVISION.
           ADD BC BS BL BD FS FL FE F32 F64 TO WS-SUM.
           IF BC  IS NUMERIC MOVE "Y" TO WS-FLAGS(1:1) END-IF.
           IF BS  IS NUMERIC MOVE "Y" TO WS-FLAGS(2:1) END-IF.
           IF BL  IS NUMERIC MOVE "Y" TO WS-FLAGS(3:1) END-IF.
           IF BD  IS NUMERIC MOVE "Y" TO WS-FLAGS(4:1) END-IF.
           IF FS  IS NUMERIC MOVE "Y" TO WS-FLAGS(5:1) END-IF.
           IF FL  IS NUMERIC MOVE "Y" TO WS-FLAGS(6:1) END-IF.
           IF FE  IS NUMERIC MOVE "Y" TO WS-FLAGS(7:1) END-IF.
           IF F32 IS NUMERIC MOVE "Y" TO WS-FLAGS(8:1) END-IF.
           IF F64 IS NUMERIC MOVE "Y" TO WS-FLAGS(9:1) END-IF.
           COMPUTE WS-MAX = FUNCTION MAX(BC BS BL BD FS FL FE F32 F64).
           DISPLAY "SUM=" WS-SUM " NUMERIC=" WS-FLAGS " MAX=" WS-MAX.
           GOBACK.
END PROGRAM W59NUMCAT.
*>--- test
*> id: pb1401_computed_numeric_class
*> rules: [GR-8.5.2.12-3, GR-8.5.2.12-4, GR-8.5.2.12-5, GR-8.5.2.12-6, GR-8.5.2.12-7, GR-8.8.4.4.4-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1401 / PB1466 - the class conditions over a COMPUTED category-numeric operand.
      *> ISO 1989:2023 8.5.2.12 items 3-7: "Each of the following is a data item of category
      *> numeric: ... 3) A LINE-COUNTER. 4) A LINAGE-COUNTER. 5) A PAGE-COUNTER. 6) A numeric
      *> function. 7) An integer function." 8.8.4.4.3 SR6/SR8 therefore admit each of them to
      *> NUMERIC, FARTHEST-FROM-ZERO, NEAREST-TO-ZERO and IN-ARITHMETIC-RANGE (COBOL-2014).
      *> Every leg used to fail: the three SR6 phrases crashed the COMPILER (a null field), and
      *> NUMERIC over a register threw NotImplemented at run time, over NUMVAL("1.5") and
      *> INTEGER(-5.5) answered FALSE (n) 2.'s all-digits test applied to the TEXT "1.5"/"-6").
      *> Expected values, derived:
      *>  NUMERIC (8.8.4.4.4 GR3 n) 1. c.): a register or a function result IS a value its carrier
      *>   holds - TRUE (L-NUM, P-NUM, NV-NUM, INT-NUM, SQ-NUM, RND-NUM); NOT NUMERIC - FALSE.
      *>   UPPER-CASE("12") is category ALPHANUMERIC, so n) 2.'s all-digits test still decides: TRUE.
      *>  NEAREST-TO-ZERO / FARTHEST-FROM-ZERO (GR3 m)/g)) against the capacity of the item the
      *>   operand references: LINAGE-COUNTER's size "is equal to the page size specified in the
      *>   LINAGE clause" (8.4.3.14.4 GR1) = 3 here, OPEN OUTPUT sets it to 1 (13.18.34.4 GR7):
      *>   NTZ before any WRITE is TRUE, after one WRITE (value 2) NTZ and FFZ are FALSE, after
      *>   a second WRITE (value 3) FFZ is TRUE. PAGE-COUNTER is 1 after INITIATE (NTZ TRUE);
      *>   LINE-COUNTER is not at its 4294967295 capacity (FFZ FALSE) - CONFORMANCE.md, the counter
      *>   registers' declared description. A function's temporary (CONFORMANCE.md DOC-A.1-92):
      *>   an INTEGER function has no fraction digits (15.2 item 5), so ABS(-1) IS NEAREST-TO-ZERO
      *>   is TRUE and INTEGER(-5.5) = -6 is not; SQRT(4) = 2 is a binary64, neither binary64
      *>   extreme - FALSE for both.
      *>  IN-ARITHMETIC-RANGE (GR3 l)): every value here is within the intermediate - TRUE.
      *>  The RANDOM leg: the class test evaluates the function ONCE, so the value drawn after it
      *>   is the THIRD of the seeded sequence, as in the reference draw (RND-SEQ).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1401CNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "pb1401-linage.tmp".
           SELECT RFILE ASSIGN TO "pb1401-report.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD PFILE LINAGE IS 3 LINES.
       01 PR PIC X(10).
       FD RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3)V9 VALUE -5.5.
       01 R1 COMP-2.
       01 R3 COMP-2.
       01 RX COMP-2.
       REPORT SECTION.
       RD RPT PAGE LIMIT IS 20 LINES FIRST DETAIL 1.
       01 D-1 TYPE DETAIL.
          02 LINE 1 COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PFILE RFILE.
           IF LINAGE-COUNTER IS NEAREST-TO-ZERO
               DISPLAY "L-NTZ-1 T" ELSE DISPLAY "L-NTZ-1 F" END-IF
           WRITE PR FROM "A"
           IF LINAGE-COUNTER IS NUMERIC
               DISPLAY "L-NUM T" ELSE DISPLAY "L-NUM F" END-IF
           IF LINAGE-COUNTER IS NOT NUMERIC
               DISPLAY "L-NOTNUM T" ELSE DISPLAY "L-NOTNUM F" END-IF
           IF LINAGE-COUNTER IS IN-ARITHMETIC-RANGE
               DISPLAY "L-IAR T" ELSE DISPLAY "L-IAR F" END-IF
           IF LINAGE-COUNTER IS NEAREST-TO-ZERO
               DISPLAY "L-NTZ-2 T" ELSE DISPLAY "L-NTZ-2 F" END-IF
           IF LINAGE-COUNTER IS FARTHEST-FROM-ZERO
               DISPLAY "L-FFZ-2 T" ELSE DISPLAY "L-FFZ-2 F" END-IF
           WRITE PR FROM "B"
           IF LINAGE-COUNTER IS FARTHEST-FROM-ZERO
               DISPLAY "L-FFZ-3 T" ELSE DISPLAY "L-FFZ-3 F" END-IF
           INITIATE RPT
           IF PAGE-COUNTER IS NUMERIC
               DISPLAY "P-NUM T" ELSE DISPLAY "P-NUM F" END-IF
           IF PAGE-COUNTER IS NOT NUMERIC
               DISPLAY "P-NOTNUM T" ELSE DISPLAY "P-NOTNUM F" END-IF
           IF PAGE-COUNTER IS NEAREST-TO-ZERO
               DISPLAY "P-NTZ T" ELSE DISPLAY "P-NTZ F" END-IF
           IF LINE-COUNTER IS FARTHEST-FROM-ZERO
               DISPLAY "LC-FFZ T" ELSE DISPLAY "LC-FFZ F" END-IF
           IF LINE-COUNTER IS IN-ARITHMETIC-RANGE
               DISPLAY "LC-IAR T" ELSE DISPLAY "LC-IAR F" END-IF
           TERMINATE RPT
           CLOSE PFILE RFILE
           IF FUNCTION NUMVAL("1.5") IS NUMERIC
               DISPLAY "NV-NUM T" ELSE DISPLAY "NV-NUM F" END-IF
           IF FUNCTION NUMVAL("1.5") IS NOT NUMERIC
               DISPLAY "NV-NOTNUM T" ELSE DISPLAY "NV-NOTNUM F" END-IF
           IF FUNCTION INTEGER(N) IS NUMERIC
               DISPLAY "INT-NUM T" ELSE DISPLAY "INT-NUM F" END-IF
           IF FUNCTION SQRT(4) IS NUMERIC
               DISPLAY "SQ-NUM T" ELSE DISPLAY "SQ-NUM F" END-IF
           IF FUNCTION UPPER-CASE("12") IS NUMERIC
               DISPLAY "UC-NUM T" ELSE DISPLAY "UC-NUM F" END-IF
           IF FUNCTION ABS(-1) IS NEAREST-TO-ZERO
               DISPLAY "ABS-NTZ T" ELSE DISPLAY "ABS-NTZ F" END-IF
           IF FUNCTION INTEGER(N) IS NEAREST-TO-ZERO
               DISPLAY "INT-NTZ T" ELSE DISPLAY "INT-NTZ F" END-IF
           IF FUNCTION SQRT(4) IS NEAREST-TO-ZERO
               DISPLAY "SQ-NTZ T" ELSE DISPLAY "SQ-NTZ F" END-IF
           IF FUNCTION SQRT(4) IS FARTHEST-FROM-ZERO
               DISPLAY "SQ-FFZ T" ELSE DISPLAY "SQ-FFZ F" END-IF
           IF FUNCTION INTEGER(3.5) IS IN-ARITHMETIC-RANGE
               DISPLAY "INT-IAR T" ELSE DISPLAY "INT-IAR F" END-IF
           IF FUNCTION NUMVAL("1.5") IS IN-ARITHMETIC-RANGE
               DISPLAY "NV-IAR T" ELSE DISPLAY "NV-IAR F" END-IF
           COMPUTE R1 = FUNCTION RANDOM(7)
           COMPUTE RX = FUNCTION RANDOM
           COMPUTE R3 = FUNCTION RANDOM
           COMPUTE RX = FUNCTION RANDOM(7)
           IF FUNCTION RANDOM IS NUMERIC
               DISPLAY "RND-NUM T" ELSE DISPLAY "RND-NUM F" END-IF
           COMPUTE RX = FUNCTION RANDOM
           IF RX = R3 DISPLAY "RND-SEQ T" ELSE DISPLAY "RND-SEQ F" END-IF
           GOBACK.
END PROGRAM PB1401CNC.
