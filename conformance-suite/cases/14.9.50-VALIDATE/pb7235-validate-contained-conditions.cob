      *>--- conformance-case
      *> id: pb7235-validate-contained-conditions
      *> rules: [GR-14.9.50.4-6, GR-13.18.41.4-5, GR-13.18.31.4-3,
      *>    GR-13.18.63.4-27, GR-13.18.17.4-1, GR-13.18.64.4-3,
      *>    GR-13.18.62.4-7, GR-13.18.27.4-2, 2014-GR-14.9.46.3-6, 2002-GR-13.16.39.3-5, 2014-GR-13.18.41.3-5, 2002-GR-13.16.60.3-2, 2014-GR-13.18.62.3-2, GR-13.18.62.4-2,
      *>    2002-GR-13.16.16.3-1, 2014-GR-13.18.17.3-1,
      *>    2002-GR-13.16.29.3-3, 2014-GR-13.18.31.3-3,
      *>    2002-GR-13.16.61.3-22, 2014-GR-13.18.63.3-23,
      *>    2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> A contained program validates its container's GLOBAL record R
      *> (§2023:13.18.27.4 GR2), whose entries write a PRESENT WHEN
      *> clause, INVALID clauses and a content-validation entry with a
      *> WHEN phrase. Each condition is written in the container, so its
      *> words name what the container sees (§2023:8.4.6.2.1 GR3a): LIM
      *> and STRICT are the container's own non-global items, and the
      *> contained program's own LIM (0) is not the one A's INVALID
      *> clause reads. MSGS shows each element's indicator after the
      *> statement (§2023:13.18.62.4): F, C, R invalid on format,
      *> content, relation; V valid; space not processed (GR6, GR7).
      *>   A  INVALID WHEN A > LIM (50) (§2023:13.18.31.4 GR3).
      *>   B  PRESENT WHEN K = "Y": with K "N" neither B nor its check
      *>      is processed (§2023:13.18.41.4 GR5 b).
      *>   C  VALID "A" "B" "C" WHEN STRICT: with STRICT false the entry
      *>      is as though omitted (§2023:13.18.63.4 GR27), so no set
      *>      is defined and C is valid.
      *>   F  INVALID WHEN E > 4: E all spaces is invalid on format and
      *>      its default 5 is established (§2023:13.18.17.4 GR1 a), so
      *>      F's condition reads 5 (§2023:13.18.17.4 GR1).
      *>   V  INVALID WHEN V (N) < N, N the VARYING counter of T: 1, 2, 3
      *>      for the three occurrences (§2023:13.18.64.4 GR3).
      *> Run 1 [VFVVVVVV]: B present and all spaces, invalid on format.
      *> Run 2 [R CFRVRV]: A 70, B absent, C "D", E spaces, V(2) 1.
      *> Run 3 [VVVVVVVV]: STRICT false, so C "D" is valid.
      *> (kb/Work PB7235: each condition was refused, COBOL7363.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LIM PIC 99 VALUE 50.
       01 MODE-FLAG PIC X VALUE "Y".
          88 STRICT VALUE "Y".
       01 R GLOBAL.
          05 A PIC 99 INVALID WHEN A > LIM.
          05 K PIC X.
          05 B PIC 9 PRESENT WHEN K = "Y".
          05 C PIC X.
             88 VALUE "A" "B" "C" VALID WHEN STRICT.
          05 E PIC 9 DEFAULT 5.
          05 F PIC 9 INVALID WHEN E > 4.
          05 T OCCURS 3 VARYING N.
             10 V PIC 9 INVALID WHEN V (N) < N.
       01 MSGS GLOBAL.
          05 MA PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR A
                      VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR A
                      VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR A
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR A.
          05 MB PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR B
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR B.
          05 MC PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR C
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR C.
          05 ME PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR E
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR E.
          05 MF PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR F
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR F.
          05 MV PIC X OCCURS 3
                      VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR V
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR V.
       PROCEDURE DIVISION.
           MOVE "30Y B31123" TO R
           CALL "PB7235CI"
           MOVE "70N D 1113" TO R
           CALL "PB7235CI"
           MOVE "N" TO MODE-FLAG
           MOVE "30Y4D31123" TO R
           CALL "PB7235CI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LIM PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           MOVE ALL "*" TO MSGS
           VALIDATE R
           DISPLAY "[" MSGS "]"
           GOBACK.
       END PROGRAM PB7235CI.
       END PROGRAM PB7235CO.
