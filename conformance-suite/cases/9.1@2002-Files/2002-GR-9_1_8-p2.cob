      *>--- conformance-case
      *> id: 2002-GR-9_1_8-p2
      *> rules: [2002-GR-9.1.8-p2, 2014-GR-9.1.8-p2, GR-9.1.8.1-p2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the ACCESS MODE clause contradicts the ORGANIZATION
      *>    clause of the same entry"}
      *> control: 2002-GR-9_1_8-p2-ok
      *> source-format: fixed
      *>---
      *> §2002:9.1.8 p2, §2014:9.1.8 p2, §2023:9.1.8.1 p2: "A file with
      *> sequential organization may be accessed only in sequential
      *> mode." The entry says SEQUENTIAL and RANDOM. The control says
      *> ACCESS MODE IS SEQUENTIAL. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "seqdata.dat"
               ORGANIZATION IS SEQUENTIAL
<<             ACCESS MODE IS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
