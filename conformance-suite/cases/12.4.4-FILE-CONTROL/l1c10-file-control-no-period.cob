      *>--- conformance-case
      *> id: l1c10-file-control-no-period
      *> rules: [FMT-12.4.4.2, 2014-FMT-12.4.3.1, 2002-FMT-12.3.3.1,
      *>    1985-SR-III.2-p213]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: l1c10-file-control-no-period-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.4.2: the general format is "FILE-CONTROL. [
      *> file-control-entry ] ...", and its period is not in brackets.
      *> §1985:III.2 p213: a paragraph header is "A reserved word,
      *> followed by the separator period, that indicates the beginning
      *> of a paragraph in the Identification and Environment
      *> Divisions". No period follows the marked FILE-CONTROL; the
      *> entry begins on the same line, as it may. A compiler that
      *> takes the period of the header as optional accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
<<     FILE-CONTROL SELECT L1C10G1 ASSIGN TO "L1C10N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD L1C10G1.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
