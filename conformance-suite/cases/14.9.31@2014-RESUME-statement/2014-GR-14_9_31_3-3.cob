      *>--- conformance-case
      *> id: 2014-GR-14_9_31_3-3
      *> rules: [2014-GR-14.9.31.3-3, 2002-GR-14.8.31.3-3,
      *>    GR-14.9.33.4-3, 2014-SR-14.9.31.2-3, 2002-SR-14.8.31.2-3,
      *>    SR-14.9.33.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.31.3 GR3 (§2002:14.8.31.3 GR3, §2023:14.9.33.4 GR3):
      *> "If procedure-name-1 is specified, control is transferred to
      *> procedure-name-1 as if a GO TO procedure-name-1 were executed."
      *> Procedure-name-1 is TAIL-S, a section of the nondeclarative
      *> portion: both of its paragraphs are executed. Fails if a
      *> section-name is refused, or if only T1 is executed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3SEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9 OCCURS 3 TIMES.
       01 IDX PIC 9 VALUE 5.
       01 R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT TAIL-S.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE T (IDX) TO R
           DISPLAY "NOT-REACHED".
       SKIPPED SECTION.
       S1.
           DISPLAY "SKIPPED-NOT-REACHED".
       TAIL-S SECTION.
       T1.
           DISPLAY "T1".
       T2.
           DISPLAY "T2"
           STOP RUN.
