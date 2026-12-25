      *>--- conformance-case
      *> id: suite02_condition_name_entry
      *> rules: [GR-13.18.33.4-2, 2014-GR-13.18.33.3-2,
      *>    2002-GR-13.16.31.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.4 GR2 (§2014:13.18.33.3 GR2,
      *> §2002:13.16.31.3 GR2): level-number 77 names a
      *> noncontiguous item, 66 a RENAMES entry and 88 a
      *> condition-name. The three entries have the formats of
      *> their level-numbers. The control of
      *> pb485-level-88-not-condition-name. A compiler that gives
      *> the 88 entry storage does not print YES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N PIC X(2) VALUE "77".
       01  G.
           05  V PIC X(3) VALUE "ABC".
               88  V-ABC VALUE "ABC".
           05  W PIC X(2) VALUE "DE".
       66  R RENAMES V THRU W.
       PROCEDURE DIVISION.
       MAIN-P.
           IF V-ABC
               DISPLAY N " " R " YES"
           ELSE
               DISPLAY N " " R " NO"
           END-IF
           STOP RUN.
