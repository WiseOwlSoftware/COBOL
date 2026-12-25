      *>--- conformance-case
      *> id: relation-of-two-variable-length-groups-incompatible
      *> rules: [2014-SR-8.8.4.1.1-12, GR-8.8.4.2.1-13,
      *>    2014-GR-8.5.1.9-p2, GR-8.5.1.12.1-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The descriptions
      *>    of the two groups show where their dynamic items start"}
      *> control: relation_of_two_compatible_variable_length_groups
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1 SR12: a comparison is defined for "Two
      *> compatible variable-length groups." §2014:8.5.1.9.1: "Two
      *> dynamic-length elementary items correspond if they start at
      *> the same relative byte positions within their groups."
      *> D1 starts after two characters and D2 after three, so neither
      *> has a corresponding item and the groups are not compatible.
      *> Both hold ABCDE. Fails if any two variable-length groups are
      *> compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGRINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1 PIC X(2) VALUE "AB".
           05  D1 PIC X DYNAMIC LENGTH VALUE "CDE".
       01  G2.
           05  A2 PIC X(3) VALUE "ABC".
           05  D2 PIC X DYNAMIC LENGTH VALUE "DE".
       01  X1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF G1 = G2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           DISPLAY X1
           STOP RUN.
