      *>--- conformance-case
      *> id: table_sort_by_the_program_collating_sequences
      *> rules: [GR-12.3.6.4-13, 2014-GR-12.3.5.3-13,
      *>    2002-GR-12.2.5.3-13, GR-14.9.40.4-5, 2014-GR-14.9.36.3-5,
      *>    2002-GR-14.8.36.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.4 GR13 (§2014:12.3.5.3 GR13, §2002:12.2.5.3
      *> GR13): "The alphanumeric program collating sequence and
      *> national program collating sequence are applied to
      *> alphanumeric and national sort or merge keys, respectively,
      *> unless" a SET statement or a COLLATING SEQUENCE phrase says
      *> otherwise. The statements sort tables and have no phrase.
      *> The table is A B C before each statement. The alphanumeric
      *> sequence is C A B and the national one B C A, so the first
      *> line is CAB and the second BCA; descending by the
      *> alphanumeric key it is BAC.
      *> Fails if the sort of a table compares its keys by the
      *> native sequence (ABC, ABC and CBA), or if one sequence
      *> governs both classes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS PA
               FOR NATIONAL IS PN.
       SPECIAL-NAMES.
           ALPHABET PA IS "CAB"
           ALPHABET PN FOR NATIONAL IS N"BCA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
           05  E OCCURS 3 TIMES.
               10  KA PIC X.
               10  KN PIC N USAGE NATIONAL.
               10  TAG PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM FILL-P
           SORT E ON ASCENDING KEY KA
           DISPLAY "ALPHANUMERIC " TAG (1) TAG (2) TAG (3)
           PERFORM FILL-P
           SORT E ON ASCENDING KEY KN
           DISPLAY "NATIONAL     " TAG (1) TAG (2) TAG (3)
           PERFORM FILL-P
           SORT E ON DESCENDING KEY KA
           DISPLAY "DESCENDING   " TAG (1) TAG (2) TAG (3)
           STOP RUN.
       FILL-P.
           MOVE "A" TO KA (1) TAG (1)
           MOVE "B" TO KA (2) TAG (2)
           MOVE "C" TO KA (3) TAG (3)
           MOVE N"A" TO KN (1)
           MOVE N"B" TO KN (2)
           MOVE N"C" TO KN (3).
