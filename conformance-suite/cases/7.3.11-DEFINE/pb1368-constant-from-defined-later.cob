      *>--- conformance-case
      *> id: pb1368-constant-from-defined-later
      *> rules: [GR-7.3.11.4-1, SR-13.10.3-8, 2014-GR-7.3.9.3-1,
      *>    2014-SR-13.10.2-8, 2014-SR-8.4.5.8-p1, 2002-SR-13.9.2-8,
      *>    2002-GR-7.2.9.3-1, SR-8.4.6.9-p1, 2002-SR-8.4.5.8-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The entry
      *>    breaks SR8 of the constant entry in each edition"}
      *> control: pb1368-constant-from-defined-later-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.4 GR1 (§2014:7.3.9.3 GR1, §2002:7.2.9.3 GR1): the
      *> variable may be used "In text that follows a DEFINE directive".
      *> The constant entry stands before the directive, so the defined
      *> condition is not "currently true" there (§2023:13.10.3 SR8,
      *> §2014:13.10.2 SR8, §2002:13.9.2 SR8; kb/Work PB1368). Fails if
      *> all directives are collected before the entries are read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT FROM LATER.
       >>DEFINE LATER AS 5
       01  C PIC 9 VALUE K.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C = 5
               DISPLAY "FIVE"
           ELSE
               DISPLAY "NOT FIVE"
           END-IF
           STOP RUN.
