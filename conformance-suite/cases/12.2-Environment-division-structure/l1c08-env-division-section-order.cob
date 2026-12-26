      *>--- conformance-case
      *> id: l1c08-env-division-section-order
      *> rules: [FMT-12.2.1, 2014-FMT-12.2.1, 2002-FMT-12.1.1,
      *>    1985-FMT-IV.6.2.3.1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: l1c08-env-division-section-order-control
      *> source-format: fixed
      *>---
      *> §2023:12.2.1 (§2014:12.2.1, §2002:12.1.1) prints the
      *> configuration section before the input-output section, and
      *> §2023:5.2.1 says that what a format holds "shall be written in
      *> the compilation group in the sequence given in the general
      *> format". §1985:IV.6.2.3: the format of the sections and
      *> paragraphs in the Environment Division "defines the order of
      *> presentation in the source program".
      *> Each of the two sections is valid; the marked one follows the
      *> input-output section. The control has them in the printed
      *> order. Fails if the sections are taken in any order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "L1C08S.DAT"
               ORGANIZATION IS SEQUENTIAL.
<<     CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  SR PIC X(4).
       PROCEDURE DIVISION.
       S-MAIN.
           DISPLAY "DONE".
           STOP RUN.
