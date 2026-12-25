      *>--- conformance-case
      *> id: flag_85_all_set
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_85_set_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR4 (§2014:7.3.12.3 GR4) a: "ALL: All of the
      *> options apply." ALL applies every option, here SET. The marked
      *> line is one that no other option flags.
      *> Fails if ALL leaves the option out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 3.
       01 VG.
          88 VG-OK VALUE "AAA".
          05 TB PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "BBB" TO VG
           DISPLAY VG
       >>FLAG-85 ALL ON
<<         SET VG-OK TO TRUE
           DISPLAY VG
           STOP RUN.
