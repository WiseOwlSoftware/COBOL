      *>--- conformance-case
      *> id: pb393_initialize_odo_group
      *> rules: [GR-14.9.20.4-8, 2014-GR-14.9.19.3-7,
      *>    2002-GR-14.8.19.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB393 (accepted from 2002: §1985:VI.6.17.3 SR4 forbids this INITIALIZE at 85, kb/Work PB5088).
      *> ISO 1989:2023 14.9.20.4 GR8: "If identifier-1 references a group data item, affected
      *> elementary data items are initialized in the sequence of their definition within the group data item.
      *> For a variable-occurrence data item, the number of occurrences initialized is determined by the rules
      *> of the OCCURS clause for a receiving data item." identifier-1 IS a receiving operand (14.9.20.3 SR7),
      *> so 13.18.38.4 GR8 decides, and it decides DIFFERENTLY per quadrant:
      *>   GR8a - data-name-1 OUTSIDE the group: "only that part of the table area that is specified by the
      *>          value of the data item referenced by data-name-1 at the start of the operation will be used".
      *>          G-OUT depends on CNT = 3, so occurrences 1..3 are initialized (to the 14.9.20.4 GR6c
      *>          alphanumeric default, SPACES); 4 and 5 are outside the operation and 13.18.38.4 GR7 makes
      *>          their content undefined, so this fixture does not read them.
      *>   GR8b - data-name-1 INSIDE the group and the group receiving: "the maximum length of the group will
      *>          be used". G-IN depends on GI-N, which is subordinate to it, so ALL FIVE occurrences are
      *>          initialized even though GI-N held 2.  INITIALIZE ... ALL TO VALUE THEN TO DEFAULT gives GI-N its
      *>          VALUE, 4, in the same statement, so four occurrences are within the count when B= reads
      *>          3 and 4: spaces.  A compiler that takes the current extent leaves 3 and 4 with YY.
      *>          INITIALIZE G-IN alone gives GI-N, an affected elementary item of category numeric, GR6c's
      *>          ZEROES, shown by N=.
      *> Before this fixture an occurs-depending group resolved to an OdoGroupPlace - a decorator over the
      *> member place - which INITIALIZE's storage-form switch met in its `_ => null` arm: this whole program
      *> compiled clean and ABORTED the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393INIODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 3.
       01 G-OUT.
          05 GO-T PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01 G-IN.
          05 GI-N PIC 9(3) VALUE 4.
          05 GI-T PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON GI-N.
       01  GI-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZ" TO GO-T (1).
           MOVE "ZZ" TO GO-T (2).
           MOVE "ZZ" TO GO-T (3).
           MOVE 5 TO GI-N.
           MOVE "YY" TO GI-T (1).
           MOVE "YY" TO GI-T (2).
           MOVE "YY" TO GI-T (3).
           MOVE "YY" TO GI-T (4).
           MOVE "YY" TO GI-T (5).
           MOVE 2 TO GI-N.
           INITIALIZE G-OUT.
           DISPLAY "A=[" GO-T (1) "][" GO-T (2) "][" GO-T (3) "]".
           INITIALIZE G-IN ALL TO VALUE THEN TO DEFAULT.
           MOVE GI-N TO GI-N-E
           DISPLAY "V=[" GI-N-E "]".
           DISPLAY "B=[" GI-T (1) "][" GI-T (3) "][" GI-T (4) "]".
           INITIALIZE G-IN.
           MOVE GI-N TO GI-N-E
           DISPLAY "N=[" GI-N-E "]".
           STOP RUN.
