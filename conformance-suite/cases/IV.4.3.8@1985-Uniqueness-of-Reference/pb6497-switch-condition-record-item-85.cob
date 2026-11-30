      *>--- conformance-case
      *> id: pb6497-switch-condition-record-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6497. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names, data-names, and record-names" in one
      *> disjoint set and §1985:IV.4.2.2.1.1.1 lets a condition-name be defined in SPECIAL-NAMES, so a switch's status
      *> name and a data item of that spelling are one nonunique name; §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers", and a switch condition-name takes none.
      *> A bare IF SW-ON beside 05 SW-ON of R1 is refused (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
