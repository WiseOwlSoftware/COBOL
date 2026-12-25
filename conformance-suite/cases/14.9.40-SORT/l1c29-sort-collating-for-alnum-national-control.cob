      *>--- conformance-case
      *> id: l1c29-sort-collating-for-alnum-national-control
      *> rules: [SR-14.9.40.3-1, 2014-SR-14.9.36.2-2,
      *>    2002-SR-14.8.36.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of l1c29-sort-collating-for-alnum-national: alphabet-
      *> name-1 defines an alphanumeric collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-NAT IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29DI.DAT".
           SELECT GF ASSIGN TO "L1C29DO.DAT".
           SELECT SF ASSIGN TO "L1C29DS.TMP".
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
               COLLATING SEQUENCE FOR ALPHANUMERIC IS N-NAT
               USING UF
               GIVING GF.
           DISPLAY "DONE"
           STOP RUN.
