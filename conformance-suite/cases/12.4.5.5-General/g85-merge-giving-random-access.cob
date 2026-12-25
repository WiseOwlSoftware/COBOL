      *>--- conformance-case
      *> id: g85-merge-giving-random-access
      *> rules: [SR-12.4.5.5.2-1, 2014-SR-12.4.4.4.2-1,
      *>    2002-SR-12.3.4.4.2-1, 1985-SR-VIII.2.4.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g85-merge-giving-random-access-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.5.2 SR1 - "The RANDOM clause shall not be
      *> specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement": REL-D, the file of the
      *> GIVING phrase of the MERGE statement, has ACCESS MODE IS
      *> RANDOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGRNDGB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-A ASSIGN TO "MRGRNDA".
           SELECT IN-B ASSIGN TO "MRGRNDB".
           SELECT OUT-C ASSIGN TO "MRGRNDC".
           SELECT REL-D ASSIGN TO "MRGRNDD"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT MRG-FILE ASSIGN TO "MRGRNDW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-A.
       01  REC-A PIC X(3).
       FD  IN-B.
       01  REC-B PIC X(3).
       FD  OUT-C.
       01  REC-C PIC X(3).
       FD  REL-D.
       01  REC-D PIC X(3).
       SD  MRG-FILE.
       01  MRG-REC PIC 9(3).
       WORKING-STORAGE SECTION.
       01  RK PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-A IN-B.
           CLOSE IN-A IN-B.
<<         MERGE MRG-FILE ON ASCENDING KEY MRG-REC USING IN-A IN-B
               GIVING REL-D.
           DISPLAY "DONE".
           STOP RUN.
