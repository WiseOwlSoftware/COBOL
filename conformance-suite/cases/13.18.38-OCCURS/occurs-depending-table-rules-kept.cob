      *>--- conformance-case
      *> id: occurs-depending-table-rules-kept
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>    2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1,
      *>    SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>    2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3,
      *>    SR-13.18.38.3-4, 2014-SR-13.18.38.2-4,
      *>    2002-SR-13.16.36.2-4, SR-13.18.38.3-2,
      *>    2014-SR-13.18.38.2-2, SR-13.18.38.3-5,
      *>    2014-SR-13.18.38.2-5, 2002-SR-13.16.36.2-5,
      *>    1985-SR-VI.5.8.3-4, SR-13.18.38.3-6,
      *>    2014-SR-13.18.38.2-6, 2002-SR-13.16.36.2-6,
      *>    1985-SR-VI.5.8.3-11, SR-13.18.38.3-8,
      *>    2014-SR-13.18.38.2-8, 2002-SR-13.16.36.2-8,
      *>    SR-13.18.38.3-9, 2014-SR-13.18.38.2-9, SR-13.18.38.3-7,
      *>    2014-SR-13.18.38.2-7, 2002-SR-13.16.36.2-7,
      *>    SR-13.18.38.3-19, SR-13.18.38.3-21, 2014-SR-13.18.38.2-21,
      *>    2002-SR-13.16.36.2-19, SR-13.18.38.3-23,
      *>    2014-SR-13.18.38.2-19]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the flagged tests occurs-depending-table-*:
      *> the same tables of format 2 without the faults. T0 is at
      *> level 05, the table in T1 is a fixed one, the keys are
      *> subordinate to their tables, have no subscript and no OCCURS
      *> clause, and the index-name IX is written in SET statements
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  M PIC 9.
       01  R0.
           05  T0 PIC X OCCURS 1 TO 3 DEPENDING N.
       01  R1.
           05  T1 OCCURS 1 TO 3 DEPENDING N. 10  E1 PIC X
                       OCCURS 3.
       01  R2.
           05  S2 PIC X.
           05  T2 OCCURS 1 TO 3 DEPENDING N ASCENDING K2.
               10  K2 PIC X.
       01  R3.
           05  T3 OCCURS 1 TO 3 DEPENDING N ASCENDING K3 L3.
               10  K3 PIC X.
               10  L3 PIC X.
       01  R4.
           05  T4 OCCURS 1 TO 3 DEPENDING N ASCENDING K4.
               10  G4.
                   15  K4 PIC X.
       01  R5.
           05  T5 OCCURS 1 TO 3 DEPENDING N ASCENDING K5.
               10  K5 PIC X.
       01  R6.
           05  T6 OCCURS 1 TO 3 DEPENDING N ASCENDING K6.
               10  K6 PIC X.
       01  R7.
           05  T7 OCCURS 1 TO 3 DEPENDING N ASCENDING K7.
               10  K7 PIC 9.
       01  R8.
           05  T8 OCCURS 1 TO 3 DEPENDING N ASCENDING K8.
               10  K8.
                   15  D8 PIC X.
       01  R9.
           05  T9 OCCURS 1 TO 3 DEPENDING N INDEXED IX.
               10  K9 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET M TO IX
           IF M = 1
               DISPLAY "OK"
           END-IF
           STOP RUN.
