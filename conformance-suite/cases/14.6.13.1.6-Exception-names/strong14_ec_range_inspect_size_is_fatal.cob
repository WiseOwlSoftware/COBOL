      *>--- conformance-case
      *> id: strong14_ec_range_inspect_size_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.110, 2014-GR-14.6.12.1.5-T14.85,
      *>    2002-GR-14.5.12.1.5-T14.74]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-RANGE-INSPECT-SIZE | Fatal |
      *> Size of replace items in INSPECT differs". The first INSPECT
      *> replaces two characters by two. The second replaces two by
      *> three, which raises the condition; its procedure completes
      *> normally and the run unit ends there because the condition is
      *> fatal: were it nonfatal, AFTER THE INSPECT would print.
       >>TURN EC-RANGE-INSPECT-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ISZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(10) VALUE "XAAXXXXXXX".
       01 F PIC X(4) VALUE "AAAA".
       01 R PIC X(4) VALUE "BBBB".
       01 N PIC 9 VALUE 2.
       01 M PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INSPECT-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INSPECT S REPLACING ALL F (1:N) BY R (1:M)
           DISPLAY S
           MOVE "XAAXXXXXXX" TO S
           MOVE 3 TO M
           INSPECT S REPLACING ALL F (1:N) BY R (1:M)
           DISPLAY "AFTER THE INSPECT"
           STOP RUN.
