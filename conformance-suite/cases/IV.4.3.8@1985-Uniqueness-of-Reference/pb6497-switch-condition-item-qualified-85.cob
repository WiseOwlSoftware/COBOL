      *>--- conformance-case
      *> id: pb6497-switch-condition-item-qualified-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes the external switch
      *>   SWITCH-1, an implementor-name (§1985:C.2 item 12), and an
      *>   external switch is "defined and named by the implementor"
      *>   (§1985:C.2 item 5); the switch condition-name the test
      *>   qualifies reaches a switch only through such a name, so no
      *>   conforming implementation is bound to accept it.
      *> kb/Work PB6497. §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) asks qualification only of a nonunique name that is
      *> explicitly referenced. SW-ON is a switch condition-name and a data item, and the data item is referenced
      *> only as SW-ON OF R1, which its qualifier makes unique; no bare SW-ON is written, so the program is legal
      *> and shows the item's value 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       01  SW-ON-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SW-ON OF R1 TO SW-ON-E1
           DISPLAY SW-ON-E1.
           STOP RUN.
