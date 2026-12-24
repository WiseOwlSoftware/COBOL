      *>--- conformance-case
      *> id: pb7726_conforming_twins_2002
      *> rules: [FMT-14.9.40.2, SR-13.10.3-2, SR-14.9.25.3-1,
      *>     FMT-14.9.11.2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The conforming twin of the pb7726 refusals of COBOL-2002: an
      *> integer constant-name specifies the ordinal of a symbolic
      *> character (ordinal 66 of the native set is A), a table SORT
      *> with no procedure phrase, a MOVE of MAX over integers, a
      *> device DISPLAY with no exception phrase, and a PERFORM of a
      *> paragraph of the same source element. MAX(4 9) is 9, and the
      *> sorted table is 123.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SC IS K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 66.
       01 G.
          05 T OCCURS 3 TIMES PIC 9.
       01 A PIC 9(2).
       01 I PIC 9 VALUE 4.
       01 J PIC 9 VALUE 9.
       01 SUBJ PIC 9(2) DEFAULT 5.
       01 SUB2 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "312" TO G.
           SORT T ON ASCENDING KEY T.
           MOVE FUNCTION MAX(I J) TO A.
           DISPLAY SC G A
           PERFORM P1.
           STOP RUN.
       P1.
           DISPLAY SUB2.
