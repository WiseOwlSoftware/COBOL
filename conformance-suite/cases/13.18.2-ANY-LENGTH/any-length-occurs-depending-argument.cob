      *>--- conformance-case
      *> id: any-length-occurs-depending-argument
      *> rules: [GR-13.18.2.4-1, 2014-GR-13.18.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.2.4 GR1 (§2002:13.16.2.3 GR1): an ANY LENGTH
      *> formal is "a zero-length item when the corresponding argument
      *> ... is a zero-length item" and otherwise n repetitions of its
      *> picture symbol "where n is the length of the corresponding
      *> argument". For an occurs-depending group that length is
      *> §2023:14.8.2.2's: "For an argument or formal parameter that is
      *> described as an occurs-depending group item passed by
      *> reference, the maximum length is used. For an occurs-depending
      *> group item passed by content, the length of the argument is
      *> determined by the rules of the OCCURS clause for a sending data
      *> item" - only the part of the table area its DEPENDING item
      *> names (§2023:13.18.38.4 GR8), zero making a group that holds
      *> only the table a zero-length item (§2002:8.5.4 item 1).
      *>   - BY CONTENT, N = 0: LEN= 0, nothing between [ ];
      *>   - BY CONTENT, N = 3: LEN= 3 [ABC];
      *>   - BY REFERENCE, N = 3: the maximum, LEN= 5 [ABCDE];
      *>   - MOVE ALL "Z" to the BY REFERENCE formal fills all five;
      *>   - a function's (BY REFERENCE) formal over a 2-position
      *>     prefix and a 5-occurrence maximum: 7;
      *>   - the DEPENDING item inside the group, WN = 2: BY REFERENCE
      *>     LEN= 6 [2AB   ], BY CONTENT LEN= 3 [2AB].
      *> A BY CONTENT leg fails if the formal takes the maximum length,
      *> a BY REFERENCE leg if it takes the current one.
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
           CALL "ALODOSUB" USING BY CONTENT G
           MOVE 5 TO N
           MOVE "ABCDE" TO G
           MOVE 3 TO N
           CALL "ALODOSUB" USING BY CONTENT G
           CALL "ALODOSUB" USING BY REFERENCE G
           CALL "ALODOFIL" USING G
           MOVE 5 TO N
           DISPLAY "G=" G
           MOVE 2 TO N
           MOVE ALODOLEN(H) TO E
           DISPLAY "FN=" E
           MOVE "2AB" TO W
           CALL "ALODOSUB" USING BY REFERENCE W
           CALL "ALODOSUB" USING BY CONTENT W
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
