      *>--- conformance-case
      *> id: string_dynamic_length_sender
      *> rules: [GR-14.9.43.4-1, 2014-GR-14.9.39.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Fails if DELIMITED BY SIZE takes an earlier or the maximum
      *> length of a dynamic-length sending item.
      *> §2023:14.9.43.4 GR1 (§2014:14.9.39.3 GR1): for "a
      *> dynamic-length elementary item, the current length of the data
      *> item is used to determine the number of characters moved." D
      *> has three characters, one, and none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDYNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       01 S PIC X(6).
       PROCEDURE DIVISION.
       M-P.
           MOVE "XYZ" TO D
           PERFORM SHOW
           MOVE "W" TO D
           PERFORM SHOW
           MOVE "" TO D
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE "......" TO S
           STRING D "Q" DELIMITED BY SIZE INTO S
           DISPLAY S.
