      *>--- conformance-case
      *> id: pb7235_table_all_ref_modified_held
      *> rules: [GR-8.4.3.2.4-2, AR-15.3-14, GR-8.4.3.3.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A table(ALL) argument with a reference modifier, followed by a
      *> user-defined function's activation, so the argument is held
      *> where it stands in the list (§2023:8.4.3.2.4 GR2: "its
      *> arguments are evaluated individually in the order specified in
      *> the list of arguments"). ALL is "as if each table element
      *> associated with that subscript position were specified"
      *> (§2023:15.3 AR14) and the reference modifier applies to each
      *> element (§2023:8.4.3.3.4 GR5), so V (ALL) (2:1) is "B", "D",
      *> "F". The activation moves "Z" to every element of the external
      *> record and returns "A"; it runs after the argument is held, so
      *> MAX ("B", "D", "F", "A") is "F" (§2023:15.59.4 RV1: "the
      *> content of the argument-1 having the greatest value", compared
      *> in the program collating sequence, here STANDARD-1), and V (1)
      *> is "ZZ" afterwards.
      *> (A held reference-modified table(ALL) argument failed to
      *> compile: kb/Work PB7235.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7235UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R EXTERNAL.
          05 V PIC X(2) OCCURS 3.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
           MOVE ALL "Z" TO R
           MOVE "A" TO RES
           GOBACK.
       END FUNCTION PB7235UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235RH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       REPOSITORY.
           FUNCTION PB7235UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R EXTERNAL.
          05 V PIC X(2) OCCURS 3.
       01 M PIC X.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO R
           MOVE FUNCTION MAX (V (ALL) (2:1), FUNCTION PB7235UF) TO M
           DISPLAY M
           DISPLAY V (1)
           STOP RUN.
       END PROGRAM PB7235RH.
