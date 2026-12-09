      *>--- conformance-case
      *> id: pb6497-switch-condition-77-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6497. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names, data-names, and record-names" in one
      *> disjoint set and §1985:IV.4.2.2.1.1.1 lets a condition-name be defined in SPECIAL-NAMES; §1985:IV.4.3.8.1 SRL2.1
      *> (cite.py: OK) requires qualification of a nonunique name, which a switch condition-name cannot take.
      *> The same over a level-77 item, with the NOT of an OFF STATUS name: refused (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  SW-OFF          PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF NOT SW-OFF DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
