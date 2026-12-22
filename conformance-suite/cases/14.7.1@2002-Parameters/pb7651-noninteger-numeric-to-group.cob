      *>--- conformance-case
      *> id: pb7651-noninteger-numeric-to-group
      *> rules: [2002-SR-14.7.1.1-2, 2002-GR-14.8.24.3-2,
      *>    2014-SR-14.8.1.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.1 rule 2: an argument passed by content to an
      *> alphanumeric group formal conforms when "a MOVE statement with
      *> the argument as the sending operand and the corresponding
      *> formal parameter as the receiving operand" is valid.
      *> §2002:14.8.24.3 GR2: "Any move that is not an elementary move
      *> is treated exactly as if it were an alphanumeric to
      *> alphanumeric elementary move, except that there is no
      *> conversion of data from one form of internal representation to
      *> another" - and Table 17 (SR8) admits an alphanumeric to
      *> alphanumeric move. So the move of the noninteger numeric item
      *> N (PIC 9V99, value 1.25) to the group G and BY CONTENT to the
      *> group formal F is valid (kb/Work PB7651, decision), and each
      *> receives N's three characters unconverted, "125": G and F are
      *> three characters long, so no fill. A compiler that refuses
      *> either as a noninteger numeric to alphanumeric elementary move,
      *> or that edits or de-scales the value, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7651M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9V99 VALUE 1.25.
       01 G.
          05 G1 PIC X(3).
       PROCEDURE DIVISION.
           MOVE N TO G
           DISPLAY "[" G "]"
           CALL "PB7651S" USING BY CONTENT N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7651S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F.
          05 F1 PIC X(3).
       PROCEDURE DIVISION USING F.
           DISPLAY "[" F "]"
           GOBACK.
       END PROGRAM PB7651S.
       END PROGRAM PB7651M.
