      *>--- conformance-case
      *> id: 2002-FMT-15_39_1
      *> rules: [2002-FMT-15.39.1, 1989-FMT-A.2.19.2]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: 2002-FMT-15_39_1-legal
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2002:15.39.1 (§1989:A.2.19.2 the same): the format is
      *> FUNCTION LENGTH ( argument-1 ), one argument. The marked
      *> line writes two.
      *> Fails if a compiler takes a list of arguments and uses the
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(5) VALUE "HELLO".
       01  WS-N PIC 9(3).
       01  WS-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE WS-N = FUNCTION LENGTH (WS-A WS-A).
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           STOP RUN.
