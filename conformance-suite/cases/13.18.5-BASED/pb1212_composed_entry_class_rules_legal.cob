*>--- conformance-case
*> id: pb1212_composed_entry_class_rules_legal
*> rules: [SR-13.18.5.3-1, SR-13.18.22.3-4, 2002-SR-13.16.5.2-1, 2014-SR-13.18.5.2-1,
*>    2002-SR-13.14.2-13, 2014-SR-13.16.2-14, 2002-SR-13.16.20.2-4,
*>    2014-SR-13.18.22.2-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB1212 - the positive twin (compile-only).  13.18.5.3 SR1 bars BASED only from class OBJECT, so `BASED` on an entry whose TYPE is a USAGE POINTER type
      *> (class pointer) is legal; 13.18.22.3 SR4 bars EXTERNAL from class object or pointer, so EXTERNAL on a TYPE of an ordinary group type is legal, and so is the
      *> record of an EXTERNAL file described with such a type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1212COMPOSEDOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W13PPB1212COMPOSEDOK.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  R TYPE WT.
       WORKING-STORAGE SECTION.
       01  WT TYPEDEF.
           05  A PIC X(3).
       01  PT TYPEDEF USAGE POINTER.
       01  P TYPE PT BASED.
       01  G TYPE WT EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
