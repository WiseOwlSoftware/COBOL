      *>--- conformance-case
      *> id: type-file-section-itself-object-reference-control
      *> rules: [2002-SR-13.16.55.2-8, 2014-SR-13.18.57.2-8,
      *>     SR-13.18.57.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control: the file record is of the other type, and OBJ-T
      *> is used in the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYFSORC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TYFSORC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR TYPE PLAIN-T.
       WORKING-STORAGE SECTION.
       01  PLAIN-T TYPEDEF PIC X(4).
       01  OBJ-T TYPEDEF USAGE OBJECT REFERENCE.
       01  W TYPE OBJ-T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
