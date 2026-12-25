      *>--- conformance-case
      *> id: suite02_clauses_in_any_order
      *> rules: [2002-SR-13.14.2-4, 2002-FMT-13.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR4: the entry-name clause, a data-name or
      *> FILLER, follows the level-number, without it the entry is
      *> a FILLER, REDEFINES follows it or the level-number, and
      *> "The remaining clauses may be written in any order." The
      *> control of suite02-clause-before-the-entry-name. A
      *> compiler with one fixed order refuses B, C or D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CAO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) USAGE DISPLAY VALUE "AB".
           05  B VALUE "CD" USAGE DISPLAY PIC X(2).
           05  C USAGE DISPLAY JUST PIC X(2).
           05  D REDEFINES C USAGE DISPLAY PIC X(2).
           05  FILLER VALUE "GH" PIC X(2).
           05  VALUE "IJ" PIC X(2).
           05  F PIC X.
           05  REDEFINES F USAGE DISPLAY PIC X.
               88  F-K VALUE "K".
       01  T IS TYPEDEF PIC X(2).
       01  U TYPE T VALUE "UV".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "EF" TO D
           MOVE "K" TO F
           IF F-K
               DISPLAY G " " U
           ELSE
               DISPLAY "NO K"
           END-IF
           STOP RUN.
