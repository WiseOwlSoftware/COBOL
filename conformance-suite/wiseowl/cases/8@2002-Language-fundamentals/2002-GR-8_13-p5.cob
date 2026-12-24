      *>--- conformance-case
      *> id: 2002-GR-8_13-p5
      *> rules: [2002-GR-8.13-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p5: "The implementor shall provide a mechanism that
      *> allows the user to specify whether to flag differences in
      *> prototypes and definitions". WiseOwl COBOL's determination
      *> (docs/CONFORMANCE.md 2002-DOC-B.1-47): the compile option
      *> --conformance-checking, on by default. Tests with two
      *> compilations show the flag and its absence
      *> (ARebuildThatChangesTheSignature_IsRepo9_UnlessCheckingIsOff).
      *> This program compiles with the checking on and has nothing to
      *> flag: its function is defined in its own compilation group.
      *> The row is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
      * FUNCTION DEFINITION FIRST IN THE COMPILATION GROUP
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           COMPUTE RES = ARG * 2
           GOBACK.
       END FUNCTION DOUBLER.
      * PROGRAM USING THE FUNCTION; NO DIFFERENCE TO FLAG
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 R PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (N) TO R
           MOVE R TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MAINPROG.
