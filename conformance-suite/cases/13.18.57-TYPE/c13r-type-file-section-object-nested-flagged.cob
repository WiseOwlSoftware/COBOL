      *>--- conformance-case
      *> id: c13r-type-file-section-object-nested-flagged
      *> rules: [2002-SR-13.16.55.2-8, 2014-SR-13.18.57.2-8,
      *>     SR-13.18.57.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-file-section-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR8 "When the TYPE clause is specified in the
      *> file section, the description of type-name-1, including its
      *> subordinate data items, shall not contain a data item described
      *> with a USAGE OBJECT REFERENCE clause."
      *> NEST-T contains such a data item through the type of its
      *> subordinate item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RTFNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rtfl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  FR TYPE NEST-T.
       WORKING-STORAGE SECTION.
       01  PLAIN-T TYPEDEF STRONG.
           05 P-K PIC X.
       01  OBJ-T TYPEDEF STRONG.
           05 O-K PIC X.
           05 O-R USAGE OBJECT REFERENCE.
       01  NEST-T TYPEDEF STRONG.
           05 N-K PIC X.
           05 N-O TYPE OBJ-T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
