      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-11
      *> rules: [2002-SR-8.4.2.2.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_4_2_2_2-11-legal
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.2 SR11: "If function-prototype-name-1 is
      *> specified, the rules for conformance specified in 14.7,
      *> Conformance for parameters and returning items, apply." The
      *> argument is passed by reference, and §2002:14.7.1.2.1 asks
      *> that its description have the same PICTURE clause as the
      *> formal parameter: N is PIC X(4) and ARG-IN PIC 9(4). The
      *> control passes a PIC 9(4).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBLPLUX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(4).
       01 RES-OUT PIC 9(5).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES-OUT.
           COMPUTE RES-OUT = ARG-IN * 2 + 1
           GOBACK.
       END FUNCTION DBLPLUX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBLPLUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBLPLUX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(4) VALUE "1234".
       01 R PIC 9(5).
       01 R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
<<         MOVE FUNCTION DBLPLUX(N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM DBLPLUM.
