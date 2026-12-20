      *>--- conformance-case
      *> id: any-length-occurs-depending-argument
      *> rules: [GR-13.18.2.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.2.4 GR1 (§2002:13.16.2.3 GR1): an ANY LENGTH
      *> formal is "a zero-length item when the corresponding argument
      *> ... is a zero-length item" and otherwise n repetitions of its
      *> picture symbol "where n is the length of the corresponding
      *> argument". An occurs-depending group's length at a reference
      *> is "only that part of the table area" its DEPENDING item names
      *> (§2023:13.18.38.4 GR8), zero making a group that holds only the
      *> table a zero-length item (§2002:8.5.4 item 1). §2023:14.8.2.2's
      *> "maximum length" for a BY REFERENCE argument is its storage,
      *> which the formal's stores still reach only n positions of.
      *> Each leg fails if the formal takes the maximum length (5, 7):
      *>   - BY REFERENCE with N = 0: LEN= 0, nothing between [ ];
      *>   - with N = 3: LEN= 3 [ABC];
      *>   - MOVE ALL "Z" to the formal with N = 3 stores 3 positions,
      *>     so G read at N = 5 is ZZZDE;
      *>   - a function's ANY LENGTH formal over a 2-position prefix and
      *>     N = 2 occurrences: 4;
      *>   - the DEPENDING item inside the group, WN = 2: LEN= 3 [2AB];
      *>   - BY CONTENT with N = 3 (the record "of the same category,
      *>     usage, and length as the argument", §2023:14.2.3 GR9):
      *>     LEN= 3 [ZZZ].
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ALODOLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       01 R PIC 9(4).
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE FUNCTION LENGTH(P) TO R
           GOBACK.
       END FUNCTION ALODOLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALODOMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALODOLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 H.
          05 HP PIC XX VALUE "HH".
          05 HC PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 W.
          05 WN PIC 9 VALUE 0.
          05 WC PIC X OCCURS 0 TO 5 TIMES DEPENDING ON WN.
       01 E PIC Z9.
       PROCEDURE DIVISION.
           CALL "ALODOSUB" USING G
           MOVE 5 TO N
           MOVE "ABCDE" TO G
           MOVE 3 TO N
           CALL "ALODOSUB" USING G
           CALL "ALODOFIL" USING G
           MOVE 5 TO N
           DISPLAY "G=" G
           MOVE 2 TO N
           MOVE ALODOLEN(H) TO E
           DISPLAY "FN=" E
           MOVE "2AB" TO W
           CALL "ALODOSUB" USING W
           MOVE 3 TO N
           CALL "ALODOSUB" USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALODOSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE FUNCTION LENGTH(P) TO E
           DISPLAY "LEN=" E " [" P "]"
           GOBACK.
       END PROGRAM ALODOSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALODOFIL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE ALL "Z" TO P
           GOBACK.
       END PROGRAM ALODOFIL.
       END PROGRAM ALODOMAIN.
