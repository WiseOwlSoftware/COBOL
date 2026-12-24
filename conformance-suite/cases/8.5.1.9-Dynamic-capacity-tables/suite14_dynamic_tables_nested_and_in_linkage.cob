      *>--- conformance-case
      *> id: suite14_dynamic_tables_nested_and_in_linkage
      *> rules: [2014-SR-8.5.1.6.3-3, SR-8.5.1.9.1-3,
      *>    2014-GR-8.5.1.6.3-p1, GR-8.5.1.9.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3 (§2023:8.5.1.9.1) item 3: a dynamic-capacity
      *> table may be defined wherever a fixed-capacity table may be,
      *> except in the file section, and "may be nested in any
      *> combination to the same number of levels as a fixed-capacity
      *> table".
      *> The dynamic table DY is within the fixed table FX, and the
      *> fixed table FF and the dynamic table DD are within DY; the
      *> function has them in its linkage section. It stores in
      *> occurrence 2 of DY of FX (1), and in occurrence 3 of DD there.
      *> Each table has occurrences of its own: DY of FX (2) keeps its
      *> values.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW181E1FC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L.
           02  FX OCCURS 2 TIMES.
             03  DY OCCURS DYNAMIC FROM 1 INITIALIZED.
               04  FF PIC X VALUE "-" OCCURS 2 TIMES.
               04  DD PIC X VALUE "=" OCCURS DYNAMIC FROM 1 INITIALIZED.
       01  R PIC X.
       PROCEDURE DIVISION USING L RETURNING R.
       MAIN-P.
           MOVE "A" TO FF (1 2 1)
           MOVE "C" TO DD (1 2 3)
           MOVE "R" TO R
           GOBACK.
       END FUNCTION FW181E1FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W181E1FC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW181E1FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  FX OCCURS 2 TIMES.
             03  DY OCCURS DYNAMIC FROM 1 INITIALIZED.
               04  FF PIC X VALUE "-" OCCURS 2 TIMES.
               04  DD PIC X VALUE "=" OCCURS DYNAMIC FROM 1 INITIALIZED.
       01  R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FW181E1FC (G) TO R
           DISPLAY R
           DISPLAY FF (1 1 1) FF (1 1 2) DD (1 1 1)
           DISPLAY FF (1 2 1) FF (1 2 2)
           DISPLAY DD (1 2 1) DD (1 2 2) DD (1 2 3)
           DISPLAY FF (2 1 1) FF (2 1 2) DD (2 1 1)
           STOP RUN.
       END PROGRAM W181E1FC.
