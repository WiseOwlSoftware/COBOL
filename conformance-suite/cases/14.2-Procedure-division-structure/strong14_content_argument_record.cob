      *>--- conformance-case
      *> id: strong14_content_argument_record
      *> rules: [GR-14.2.3-9, 2014-GR-14.2.3-9, 2002-GR-14.1.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR9 (§2014:14.2.3 GR9, §2002:14.1.3 GR9): what the
      *> record of an argument passed by content is.
      *> 1. A program without a program-specifier and without NESTED:
      *>    the record has the length of the argument, which is moved to
      *>    it "without conversion". N holds +007 with a separate sign;
      *>    the formal parameter of 4 characters shows [+007]. A MOVE
      *>    from the numeric item would give [007 ].
      *> 2. "the maximum length is used if the argument is described as a
      *>    variable-occurrence data item": G has 2 + 2 characters now, 7
      *>    at most, and the called program fills and shows all 7.
      *> 3. With NESTED a numeric formal parameter receives the argument
      *>    as by "a COMPUTE statement without the ROUNDED phrase": 5.67
      *>    arrives as 5.6 (rounded: 5.7; copied as characters: 56.7).
      *> 4. With ANY LENGTH the record has the argument's length: 3, 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CARM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) SIGN LEADING SEPARATE VALUE 7.
       01 C PIC 9 VALUE 2.
       01 G.
          05 G1 PIC X(2) VALUE "ab".
          05 G2 PIC X OCCURS 1 TO 5 DEPENDING ON C.
       01 D PIC 9V99 VALUE 5.67.
       01 A3 PIC X(3) VALUE "xyz".
       01 A7 PIC X(7) VALUE "abcdefg".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CARA" USING BY CONTENT N
           CALL "S14CARB" USING BY CONTENT G
           CALL "S14CARC" AS NESTED USING BY CONTENT D
           CALL "S14CARD" AS NESTED USING BY CONTENT A3
           CALL "S14CARD" AS NESTED USING BY CONTENT A7
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.9.
       LINKAGE SECTION.
       01 L PIC 9(2)V9.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE L TO E
           DISPLAY "COMPUTED [" E "]"
           GOBACK.
       END PROGRAM S14CARC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE FUNCTION LENGTH (L) TO E
           DISPLAY "LENGTH " E " [" L "]"
           GOBACK.
       END PROGRAM S14CARD.
       END PROGRAM S14CARM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CARA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "UNCONVERTED [" L "]"
           GOBACK.
       END PROGRAM S14CARA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CARB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(7).
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE "TUVWXYZ" TO L
           DISPLAY "MAXIMUM [" L "]"
           GOBACK.
       END PROGRAM S14CARB.
