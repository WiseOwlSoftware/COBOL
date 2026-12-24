      *>--- conformance-case
      *> id: rc09_switch_scope_is_the_run_unit
      *> rules: [2002-GR-12.2.6.3-4, 2014-GR-12.3.6.3-4,
      *>    GR-12.3.7.4-4, 2002-GR-12.2.6.3-3, 2002-GR-14.8.35.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR4 (§2002:12.2.6.3 GR4; §2014:12.3.6.3 GR4):
      *> the implementor defines the scope of each external switch. The
      *> documented scope is the run unit: a
      *> separately compiled program sees and changes the one switch,
      *> and CANCEL of that program does not reset it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC09SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-35 IS SA ON STATUS IS A-ON OFF STATUS IS A-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-OFF DISPLAY "MAIN OFF".
           SET SA TO ON.
           CALL "RC09SWB".
           IF A-OFF DISPLAY "MAIN SEES OFF"
           ELSE DISPLAY "MAIN SEES ON".
           SET SA TO ON.
           CANCEL "RC09SWB".
           IF A-ON DISPLAY "KEPT" ELSE DISPLAY "RESET".
           STOP RUN.
       END PROGRAM RC09SW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC09SWB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-35 IS SB ON STATUS IS B-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B-ON DISPLAY "SUB SEES ON"
           ELSE DISPLAY "SUB SEES OFF".
           SET SB TO OFF.
       END PROGRAM RC09SWB.
