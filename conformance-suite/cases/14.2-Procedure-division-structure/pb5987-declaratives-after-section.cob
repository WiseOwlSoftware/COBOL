      *>--- conformance-case
      *> id: pb5987-declaratives-after-section
      *> rules: [FMT-14.2.1, 1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb5987-declaratives-after-section-ok
      *> source-format: fixed
      *>---
      *> §2023:14.3 (§1985:IV 6.4.1.1): declarative sections shall be
      *> grouped at the beginning of the procedure division, preceded by
      *> DECLARATIVES and followed by END DECLARATIVES. The declaratives
      *> follow a section. The control puts them first. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987AS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987AS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
<<     DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
