      *>--- conformance-case
      *> id: suite02_filler_item_in_its_group
      *> rules: [GR-13.18.20.4-1, 2014-GR-13.18.20.3-1,
      *>    2002-GR-13.16.18.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.20.4 GR1 (§2014:13.18.20.3 GR1,
      *> §2002:13.16.18.3 GR1): FILLER may name a data item. Its
      *> characters are seen in its group only. The control of
      *> 2002-GR-13_16_18_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FILLER PIC X VALUE "A".
           05  NAMED PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY REC
           DISPLAY NAMED OF REC
           STOP RUN.
