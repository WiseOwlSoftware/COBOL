      *>--- conformance-case
      *> id: 2014-SR-14_3-p1
      *> rules: [1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    conflict: "the DECLARATIVES header, which END DECLARATIVES shall
      *>    close, and the header of MAIN-S, a section with no USE
      *>    statement that therefore belongs after it"}
      *> control: 2014-SR-14_3-p1-ok
      *> source-format: fixed
      *>---
      *> §2023:14.3 (§1985:IV 6.4.1.1): declarative sections shall be
      *> grouped at the beginning of the procedure division, preceded by
      *> DECLARATIVES and followed by END DECLARATIVES. END DECLARATIVES
      *> is missing. The control writes it. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3NOEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D3NOEND.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
<<     DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "D".
<<     MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
       END PROGRAM D3NOEND.
