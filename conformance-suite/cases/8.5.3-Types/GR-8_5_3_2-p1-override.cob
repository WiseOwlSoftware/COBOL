      *>--- conformance-case
      *> id: GR-8_5_3_2-p1-override
      *> rules: [GR-8.5.3.2-p1, SR-13.18.57.3-5,
      *>    2014-GR-8.5.3.1-p1, 2014-SR-13.18.57.2-5,
      *>    2002-GR-8.5.3.1-p1, 2002-SR-13.16.55.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The group
      *>    violates syntax rule 5 of 13.18.57.3"}
      *> control: sign_of_a_type_below_plain_groups_control
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.2 (§2002:8.5.3.1 and §2014:8.5.3.1 likewise): the
      *> characteristics of a type declaration "cannot be overridden by
      *> specifications on a group superordinate to the typed item."
      *> §2023:13.18.57.3 SR5: "No group item to which the subject of
      *> the entry is subordinate shall contain a GROUP-USAGE, SIGN, or
      *> USAGE clause." In the marked line the group G, two levels
      *> above the item N that has a TYPE clause, has a SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RA6C060A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC S9(3) SIGN TRAILING SEPARATE.
<<     01  G SIGN LEADING SEPARATE. 05  H. 10  N TYPE T-NUM.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO N
           IF G = "012-" DISPLAY "SIGN OF THE TYPE"
           ELSE DISPLAY "ANOTHER SIGN" END-IF
           STOP RUN.
