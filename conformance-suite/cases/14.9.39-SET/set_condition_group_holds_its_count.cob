      *>--- conformance-case
      *> id: set_condition_group_holds_its_count
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Fails if the length of the group is taken from the old value of
      *> the count within it.
      *> §2023:14.9.39.4 GR6 and GR7 (§2014:14.9.35.3 GR6 and GR7): the
      *> length of a group with a table "is determined as specified in
      *> 13.18.38, OCCURS clause". §2023:13.18.38.4 GR8
      *> (§2014:13.18.38.3 GR8): the count is within the group, and "If
      *> the group is a receiving operand, the maximum length of the
      *> group will be used."
      *> The count is 1 before each SET, and the value of the
      *> condition-name puts 4 in it and four characters after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCNGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          88 G-ON VALUE "4ABCD" WHEN SET TO FALSE IS "4WXYZ".
          05 C PIC 9.
          05 E PIC X OCCURS 1 TO 4 TIMES DEPENDING ON C.
       PROCEDURE DIVISION.
       M-P.
           MOVE "4efgh" TO G
           MOVE 1 TO C
           SET G-ON TO TRUE
           DISPLAY G
           MOVE 1 TO C
           SET G-ON TO FALSE
           DISPLAY G
           STOP RUN.
