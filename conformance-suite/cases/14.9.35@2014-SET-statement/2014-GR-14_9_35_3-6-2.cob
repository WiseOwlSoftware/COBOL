      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-6-2
      *> rules: [2014-GR-14.9.35.3-6, GR-14.9.39.4-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR6 (§2023:14.9.39.4 GR6), the SET statement
      *> with the TRUE phrase: "If the length of the conditional
      *> variable is zero, the SET statement leaves it unchanged."
      *> D has no VALUE clause, so its length is zero in the initial
      *> state of the program (§2014:14.6.2.1.2.1, §2023:14.6.2.3.2),
      *> and the first SET leaves it so. D is not of length zero when
      *> it holds "XYZ": the literal of the TRUE phrase is its new
      *> content, and gives it the length 2.
      *> Fails if the literal is stored in the item of length zero,
      *> or if the SET that follows the MOVE stores nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 10.
          88 D-ON VALUE "AB" WHEN SET TO FALSE "CD".
       PROCEDURE DIVISION.
           SET D-ON TO TRUE
           DISPLAY "D1=[" D "]"
           MOVE "XYZ" TO D
           SET D-ON TO TRUE
           DISPLAY "D2=[" D "]"
           STOP RUN.
