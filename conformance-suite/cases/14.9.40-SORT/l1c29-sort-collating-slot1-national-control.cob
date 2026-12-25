      *>--- conformance-case
      *> id: l1c29-sort-collating-slot1-national-control
      *> rules: [SR-14.9.40.3-1, 2014-SR-14.9.36.2-2,
      *>    2002-SR-14.8.36.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of l1c29-sort-collating-slot1-national: alphabet-name-1
      *> defines an alphanumeric collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-AN IS STANDARD-1
           ALPHABET N-NAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29CI.DAT".
           SELECT GF ASSIGN TO "L1C29CO.DAT".
           SELECT SF ASSIGN TO "L1C29CS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT UF
           MOVE "B222" TO UF-REC
           WRITE UF-REC
           CLOSE UF
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS A-AN
               USING UF
               GIVING GF.
           DISPLAY "DONE"
           STOP RUN.
