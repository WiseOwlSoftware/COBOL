      *>--- conformance-case
      *> id: pb6993_assign_using_subscript_not_literal
      *> rules: [SR-12.4.5.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING subscript is a data-name, not
      *> an integer literal: WiseOwl COBOL requires each subscript of a
      *> data-name-n clause operand to be an integer literal
      *> (docs/conformance, D-CLAUSE-SUBSCRIPT), COBOL7354.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (I)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
