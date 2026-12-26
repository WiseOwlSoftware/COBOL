      *>--- conformance-case
      *> id: l1c08-env-division-section-order-control
      *> rules: [FMT-12.2.1, 2014-FMT-12.2.1, 2002-FMT-12.1.1,
      *>    1985-FMT-IV.6.2.3.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of l1c08-env-division-section-order: the same two
      *> sections in the order in which §2023:12.2.1 and
      *> §1985:IV.6.2.3.1 print them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "L1C08S.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  SR PIC X(4).
       PROCEDURE DIVISION.
       S-MAIN.
           DISPLAY "DONE".
           STOP RUN.
