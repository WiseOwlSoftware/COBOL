      *>--- conformance-case
      *> id: condition_names_of_the_validation_format_qualified
      *> rules: [2002-SR-13.14.2-21, 2014-SR-13.16.2-23,
      *>    SR-13.16.3-23]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR23, of FORMATS 3 AND 4 (§2014:13.16.2 SR23,
      *> §2002:13.14.2 SR21): "Each condition-name is subordinate to the
      *> data-name with which it is associated."
      *> V-OK is the condition-name of two entries of format 4, one
      *> under A1 and one under B1. Being subordinate, each is made
      *> unique by its conditional variable. A1 holds Y and B1 holds N;
      *> SET gives Y to B1 and leaves C1, the next item, alone.
      *> Fails if a compiler enters the names of format 3 only under
      *> their variable: the qualified name is unknown, or is the first
      *> V-OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CNQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A1 PIC X VALUE "Y".
               88  V-OK VALUE "Y" IS VALID.
           05  B1 PIC X VALUE "N".
               88  V-OK VALUE "Y" IS VALID.
           05  C1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF V-OK OF A1 DISPLAY "A1 TRUE" ELSE DISPLAY "A1 FALSE"
           END-IF
           IF V-OK OF B1 DISPLAY "B1 TRUE" ELSE DISPLAY "B1 FALSE"
           END-IF
           MOVE "X" TO A1
           SET V-OK IN B1 TO TRUE
           DISPLAY G
           STOP RUN.
