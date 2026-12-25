      *>--- conformance-case
      *> id: c13r-type-file-section-legal
      *> rules: [2002-SR-13.16.55.2-8, 2014-SR-13.18.57.2-8,
      *>     SR-13.18.57.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal form of the rule whose violations are the
      *> flagged tests c13r-type-file-section-object*: each of those is
      *> this program with the file record typed by another of its type
      *> declarations.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RTFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rtfl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR TYPE PLAIN-T.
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
