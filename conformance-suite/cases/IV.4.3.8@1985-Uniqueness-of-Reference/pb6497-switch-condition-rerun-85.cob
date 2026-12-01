      *>--- conformance-case
      *> id: pb6497-switch-condition-rerun-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6497 review R1-1. The I-O-CONTROL RERUN clause's condition-name-1 is a reference to a
      *> SPECIAL-NAMES switch condition-name like IF's. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names,
      *> data-names, and record-names" in one disjoint set, and §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers which precludes any ambiguity of
      *> reference"; a switch condition-name takes none. RERUN ... EVERY SW-ON beside 05 SW-ON of R1 is refused
      *> (COBOL1639), though the procedure division names the data item only as SW-ON OF R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       I-O-CONTROL.
           RERUN ON SYSRR EVERY SW-ON.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY SW-ON OF R1.
           STOP RUN.
