      *>--- conformance-case
      *> id: pb695_dynamic_length_omitted
      *> rules: [FMT-13.18.19.2, 2014-FMT-13.16.1, 2014-FMT-13.18.19.1,
      *>    2014-GR-13.18.19.3-1, FMT-13.16.2, GR-13.18.19.4-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.2 (§2014:13.18.19.1 the same): LENGTH and, in
      *> the LIMIT phrase, IS are optional words of the DYNAMIC LENGTH
      *> clause. D-BARE has the word DYNAMIC alone, D-LIMIT has the
      *> LIMIT phrase without IS.
      *> §2023:13.18.19.4 GR1: "the length of the data item defined by
      *> the entry can vary", so each item has the length of the value
      *> moved to it, first three or four characters and then one.
      *> Fails if a form is refused or the length does not vary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695DYNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-BARE  PIC X DYNAMIC.
       01  D-LIMIT PIC X DYNAMIC LIMIT 30.
       01  L1 PIC Z9.
       01  L2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO D-BARE
           MOVE "WXYZ" TO D-LIMIT
           PERFORM SHOW-P
           MOVE "D" TO D-BARE D-LIMIT
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE FUNCTION LENGTH (D-BARE) TO L1
           MOVE FUNCTION LENGTH (D-LIMIT) TO L2
           DISPLAY L1 " [" D-BARE "] " L2 " [" D-LIMIT "]".
