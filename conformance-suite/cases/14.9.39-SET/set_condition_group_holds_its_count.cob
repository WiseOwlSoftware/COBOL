      *>--- conformance-case
      *> id: set_condition_group_holds_its_count
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7, 2002-GR-14.8.35.3-5, 2002-GR-14.8.35.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Fails if the length of the group is taken from the old value of
      *> the count within it.
      *> §2023:14.9.39.4 GR6 and GR7 (§2014:14.9.35.3 GR6 and GR7,
      *> §2002:14.8.35.3 GR5 and GR6 with §2002:13.16.36.3 GR8): the
      *> length of a group with a table "is determined as specified in
      *> 13.18.38, OCCURS clause". §2023:13.18.38.4 GR8
      *> (§2014:13.18.38.3 GR8): the count is within the group, and "If
      *> the group is a receiving operand, the maximum length of the
      *> group will be used."
      *> The count is 1 before each SET, and the value of the
      *> condition-name puts 4 in it and four characters after it.
      *> GN is a national group with the same table. GB is a bit group,
      *> whose count cannot stand within it: its length is that of the
      *> three occurrences CB gives (GR8), so a value of two bits is
      *> followed by a zero in the third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCNGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          88 G-ON VALUE "4ABCD" WHEN SET TO FALSE IS "4WXYZ".
          05 C PIC 9.
          05 E PIC X OCCURS 1 TO 4 TIMES DEPENDING ON C.
       01 GN GROUP-USAGE NATIONAL.
          88 GN-ON VALUE N"4ABCD" WHEN SET TO FALSE IS N"4WXYZ".
          05 CN PIC 9.
          05 EN PIC N OCCURS 1 TO 4 TIMES DEPENDING ON CN.
       01 CB PIC 9 VALUE 3.
       01 GB GROUP-USAGE BIT.
          88 GB-ON VALUE B"10" WHEN SET TO FALSE IS B"01".
          05 EB PIC 1 OCCURS 1 TO 4 TIMES DEPENDING ON CB.
       PROCEDURE DIVISION.
       M-P.
           MOVE "4efgh" TO G
           MOVE 1 TO C
           SET G-ON TO TRUE
           DISPLAY G
           MOVE 1 TO C
           SET G-ON TO FALSE
           DISPLAY G
           MOVE N"4efgh" TO GN
           MOVE 1 TO CN
           SET GN-ON TO TRUE
           IF GN = N"4ABCD" DISPLAY "NATIONAL TRUE" END-IF
           MOVE 1 TO CN
           SET GN-ON TO FALSE
           IF GN = N"4WXYZ" DISPLAY "NATIONAL FALSE" END-IF
           MOVE B"111" TO GB
           SET GB-ON TO TRUE
           IF EB (1) = B"1" AND EB (2) = B"0" AND EB (3) = B"0"
               DISPLAY "BIT TRUE"
           END-IF
           MOVE B"111" TO GB
           SET GB-ON TO FALSE
           IF EB (1) = B"0" AND EB (2) = B"1" AND EB (3) = B"0"
               DISPLAY "BIT FALSE"
           END-IF
           STOP RUN.
