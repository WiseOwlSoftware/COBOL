      *>--- conformance-case
      *> id: pb7895-content-entry-of-a-variable-length-group
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7895. A refusal: "The subject of the entry shall not
      *> be a strongly-typed group item or a variable-length group."
      *> (§2014:13.18.63.2 SR1, §2023:13.18.63.3 SR1.) D is a
      *> dynamic-capacity table, so G is a variable-length group, and
      *> its level 88 entry has a VALUE clause.
      *> Control: pb7895_content_entry_of_a_group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          88 VALUE "AB" IS INVALID.
          05 F1 PIC X(2).
          05 D PIC X OCCURS DYNAMIC TO 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
