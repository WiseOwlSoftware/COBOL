      *>--- conformance-case
      *> id: pb4297-communication-reserved-85-2002
      *> rules: [SR-8.3.2.1-1, 2002-SR-8.3.1.1-1, 2002-SR-8.3.1.1.3-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: pb301-column-reserved-at-every-edition-control
      *>---
      *> kb/Work PB4297 - the edition half of
      *> pb4297_communication_user_defined_from_2014. COMMUNICATION is
      *> reserved in 1985 (§1985:IV.8) and in 2002 (§2002:8.9), and
      *> 2014 withdrew it (§2014:E.2 item 19). So "Reserved words shall
      *> not be used as user-defined words or system-names"
      *> (§2002:8.3.1.1 SR1, §2023:8.3.2.1 SR1) forbids the marked
      *> data-name in both. The control names the item with a word of
      *> no list.
      *> Fails if a word is free at every edition because a later one
      *> withdrew it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4297C02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 COMMUNICATION PIC X(3) VALUE "W22".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
