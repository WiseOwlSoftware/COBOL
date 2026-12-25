      *>--- conformance-case
      *> id: suite85-corresponding-reference-modified
      *> rules: [1985-GR-VI.6.4.3-4]
      *> flag: {kind: syntax, at: [85], why: "the rule forbids a form of the source: neither D1 nor D2 may be reference modified"}
      *> control: 1985-GR-VI_6_4_3-4
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR4: "Neither D1 nor D2 may be reference
      *> modified." D1 is the group after CORRESPONDING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85CORM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 A PIC X(2) VALUE "ab".
           05 B PIC X(2) VALUE "cd".
       01 G2.
           05 A PIC X(2) VALUE "--".
           05 B PIC X(2) VALUE "--".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE CORRESPONDING G1 (1:2) TO G2.
           DISPLAY G2.
           STOP RUN.
