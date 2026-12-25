      *>--- conformance-case
      *> id: 2014-SR-14_9_26_2-2-2
      *> rules: [2014-SR-14.9.26.2-2, 2002-SR-14.8.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VIII.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-relative-random-control
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.2 SR2: "The EXTEND phrase shall be specified only
      *> if the access mode of the file connector referenced by
      *> file-name-1 is sequential". §2002:14.8.26.2 SR2 and
      *> §2023:14.9.27.3 SR2 are the same.
      *> The access mode of F is dynamic. Fails if EXTEND is refused
      *> for random access only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPXRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d056r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN EXTEND F.
           STOP RUN.
