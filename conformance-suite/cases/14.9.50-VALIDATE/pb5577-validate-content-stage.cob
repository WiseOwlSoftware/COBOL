      *>--- conformance-case
      *> id: pb5577-validate-content-stage
      *> rules: [FMT-13.18.11.2, SR-13.18.11.3-1, GR-13.18.11.4-1,
      *>    GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4,
      *>    FMT-13.18.63.2, SR-13.18.63.3-36, SR-13.18.63.3-39,
      *>    GR-13.18.63.4-24, GR-13.18.63.4-25, GR-13.18.63.4-26,
      *>    GR-13.18.63.4-27, GR-13.18.63.4-28, GR-13.18.63.4-29,
      *>    GR-13.16.4-4, SR-14.9.50.3-3, GR-14.9.50.4-1,
      *>    GR-14.9.50.4-4, GR-14.9.50.4-5, GR-14.9.50.4-6,
      *>    GR-14.9.50.4-7, GR-14.9.50.4-8, GR-14.9.50.4-9,
      *>    GR-14.9.50.4-10, GR-13.18.40.4-15, GR-13.18.60.4-3,
      *>    DOC-A.1-86, 2014-DOC-A.4.13-1, 2014-DOC-A.4.13-7,
      *>    2014-DOC-A.4.13-9, 2014-GR-13.16.3-4, 2014-GR-13.18.33.3-2,
      *>    2014-GR-13.18.63.3-21, 2014-GR-13.18.63.3-23,
      *>    2014-GR-14.9.46.3-5, 2014-GR-14.9.46.3-4,
      *>    2014-GR-14.9.46.3-6, FMT-13.16.2, 2002-GR-13.14.3-4,
      *>    2002-GR-13.16.61-p1, 2002-GR-13.16.31.3-2, GR-13.18.33.4-2,
      *>    2014-FMT-13.18.63.1, 2002-FMT-13.16.61.1,
      *>    2014-SR-13.18.63.2-32, 2002-SR-13.16.61.2-29,
      *>    2002-GR-14.8.46.3-6, 2002-FMT-13.16.11.1,
      *>    2014-FMT-13.18.11.1, 2002-FMT-13.14.1, 2002-GR-14.8.46.3-4,
      *>    2002-SR-13.16.11.2-1, 2014-SR-13.18.11.2-1,
      *>    2002-GR-13.16.11.3-1, 2014-GR-13.18.11.3-1,
      *>    2002-GR-13.16.61.3-20, 2002-GR-13.16.61.3-21,
      *>    2014-GR-13.18.63.3-22, 2002-GR-13.16.61.3-22,
      *>    2002-GR-13.16.61.3-23, 2014-GR-13.18.63.3-24,
      *>    2002-GR-13.16.61.3-24, 2014-GR-13.18.63.3-25,
      *>    2002-GR-14.8.46.3-5, 2002-GR-14.8.46.3-7,
      *>    2014-GR-14.9.46.3-7, DOC-A.4.14-1, DOC-A.4.14-9,
      *>    GR-14.6.13.1.6-T13.156, 2014-GR-14.6.12.1.5-T14.131,
      *>    2002-GR-14.5.12.1.5-T14.120, GR-14.6.13.1.6-T13.157,
      *>    2014-GR-14.6.12.1.5-T14.132, 2002-GR-14.5.12.1.5-T14.121,
      *>    2002-SR-13.16.61.2-7, 2014-SR-13.18.63.2-7,
      *>    SR-13.18.63.3-17]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46, a required element
      *> at 2002), its CONTENT VALIDATION stage: the CLASS clause
      *> (§2023:13.18.11; §2002:13.16.11) and the level-88 entries written
      *> in the content-validation format (§2023:13.18.63 format 5;
      *> §2002:13.16.61 format 5). GR6 c): "Each of the operand's data
      *> items whose description contains a CLASS clause or is followed by
      *> one or more 88-level entries with the VALID or INVALID phrase is
      *> now checked ... If any data item fails any of these checks, its
      *> internal indicator is set to invalid on content." GR6 e) then
      *> sets EC-VALIDATE-FORMAT and EC-VALIDATE-CONTENT, each nonfatal.
      *> The record is 15 characters:
      *>   R-NAME X(4) CLASS ALPHABETIC-UPPER   (GR3: each character)
      *>   R-QTY  99   88 VALUES 1 THRU 50 VALID (GR23: allowed set)
      *>   R-CODE X    88 R-BAD VALUE "X" "Z" INVALID (GR24: forbidden)
      *>   R-GRP       CLASS HEXDIG over R-G1, R-G2 (CLASS GR4)
      *>   R-TAB  X OCCURS 3, 88 VALUE "A" THRU "C" VALID (each occurrence)
      *>   R-FLAG X    88 VALUES "Y" "N" VALID WHEN STRICT = 1 (GR22)
      *>   R-DEF  X(2) DEFAULT "OK", 88 VALUE "OK" VALID: all spaces
      *>          establishes the default, which the check reads
      *>          (§2023:13.18.17.4 GR1: "any subsequent reference ... uses
      *>          the default value").
      *> Expected, case by case:
      *>  1 every element valid: nothing raised.
      *>  2 "AbCD" has a lower-case letter: CONTENT.
      *>  3 60 is outside 1 THRU 50: CONTENT.
      *>  4 "7x" is not numeric, so invalid on FORMAT, and an elementary
      *>    item invalid on format is not content checked (GR5): FORMAT only.
      *>  5 "Z" is in the INVALID set: CONTENT.
      *>  6 R-G2 "G" is no HEXDIG character: CONTENT.
      *>  7 R-TAB (3) "D" is outside "A" THRU "C": CONTENT.
      *>    (The IN phrase names a STANDARD-1 alphabet, so the range
      *>    holds these three letters on every computer.)
      *>  8 R-FLAG "Q" with STRICT = 1: CONTENT; with STRICT = 0 the entry is
      *>    ignored, so no set is defined and nothing is raised.
      *>  9 R-DEF all spaces takes its default "OK": valid; "NO": CONTENT.
      *> 10 R-QTY "7x" and R-CODE "X": FORMAT, then CONTENT (GR6 e
      *>    order); only the first selects (§2023:14.9.49.4 GR11).
      *> 11 R-BAD names a condition, "used in the same way" as format 3
      *>    (§2023:13.16.4 GR4): IF R-BAD is true for "X".
      *> 12 checking off: the statement raises nothing.
      *> The content is never changed (GR5): case 10 displays the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-ORDER IS STANDARD-1
           CLASS HEXDIG IS "0" THRU "9" "A" "B" "C" "D" "E" "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STRICT        PIC 9 VALUE 1.
       01  REC.
           05  R-NAME    PIC X(4) CLASS IS ALPHABETIC-UPPER.
           05  R-QTY     PIC 99.
               88  VALUES 1 THRU 50 VALID.
           05  R-CODE    PIC X.
               88  R-BAD VALUE "X" "Z" IS INVALID.
           05  R-GRP     CLASS HEXDIG.
               10  R-G1  PIC X.
               10  R-G2  PIC X.
           05  R-TAB     PIC X OCCURS 3.
               88  VALUE "A" THRU "C" IN ISO-ORDER VALID.
           05  R-FLAG    PIC X.
               88  VALUES "Y" "N" ARE VALID WHEN STRICT = 1.
           05  R-DEF     PIC X(2) DEFAULT "OK".
               88  VALUE "OK" VALID.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           MOVE "ABCD10A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "2 R-NAME lower case"
           MOVE "AbCD10A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "3 R-QTY out of range"
           MOVE "ABCD60A01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "4 R-QTY not numeric"
           MOVE "ABCD7xA01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "5 R-CODE forbidden"
           MOVE "ABCD10Z01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "6 R-G2 not HEXDIG"
           MOVE "ABCD10A0GABCYOK" TO REC
           VALIDATE REC
           DISPLAY "7 R-TAB (3) out of range"
           MOVE "ABCD10A01ABDYOK" TO REC
           VALIDATE REC
           DISPLAY "8 R-FLAG strict"
           MOVE "ABCD10A01ABCQOK" TO REC
           VALIDATE REC
           DISPLAY "8 R-FLAG not strict"
           MOVE 0 TO STRICT
           VALIDATE REC
           DISPLAY "9 R-DEF spaces"
           MOVE "ABCD10A01ABCY  " TO REC
           VALIDATE REC
           DISPLAY "9 R-DEF NO"
           MOVE "ABCD10A01ABCYNO" TO REC
           VALIDATE REC
           DISPLAY "10 format and content"
           MOVE "ABCD7xX01ABCYOK" TO REC
           VALIDATE REC
           DISPLAY "10 unchanged: " REC
           DISPLAY "11 condition-name"
           IF R-BAD
               DISPLAY "R-BAD true"
           END-IF
           >>TURN EC-VALIDATE CHECKING OFF
           DISPLAY "12 checking off"
           VALIDATE REC
           DISPLAY "done"
           STOP RUN.
