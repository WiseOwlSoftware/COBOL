      *>--- conformance-case
      *> id: read-into-strong-group-two-areas-of-its-type
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-into-strong-group-two-areas-of-its-type-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR3, §2014:14.9.29.2 SR2 and §2023:14.9.30.3
      *> SR2: "If identifier-1 is a strongly-typed group item, there
      *> shall be at most one record area subordinate to the FD for
      *> file-name-1." Each of the two record areas has the type of W,
      *> so a compiler that checks the type of each area and does not
      *> count them accepts the READ. No program breaks this half of
      *> the rule alone: the second area redefines a strongly-typed
      *> item (§2023:13.18.57.3 SR4), and with two record descriptions
      *> b) of the rule on the INTO phrase asks for an alphanumeric
      *> group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3STR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3STR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR TYPE T1.
       01  FS TYPE T1.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(4).
       01  W TYPE T1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO A1 OF FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W.
           CLOSE F.
           STOP RUN.
