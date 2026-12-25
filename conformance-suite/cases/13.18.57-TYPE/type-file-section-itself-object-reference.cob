      *>--- conformance-case
      *> id: type-file-section-itself-object-reference
      *> rules: [2002-SR-13.16.55.2-8, 2014-SR-13.18.57.2-8,
      *>     SR-13.18.57.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: type-file-section-itself-object-reference-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR8 "When the TYPE clause is specified in
      *> the file section, the description of type-name-1, including
      *> its subordinate data items, shall not contain a data item
      *> described with a USAGE OBJECT REFERENCE clause." OBJ-T is
      *> itself described with that clause and has no subordinate
      *> item. Fails if only the subordinate items of the type are
      *> looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYFSOR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TYFSOR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  FR TYPE OBJ-T.
       WORKING-STORAGE SECTION.
       01  PLAIN-T TYPEDEF PIC X(4).
       01  OBJ-T TYPEDEF USAGE OBJECT REFERENCE.
       01  W TYPE OBJ-T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
