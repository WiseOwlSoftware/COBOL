      *>--- conformance-case
      *> id: switch_condition_name_of_one_status_alone
      *> rules: [GR-12.3.7.4-2, 2014-GR-12.3.6.3-2,
      *>    2002-GR-12.2.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR2 (§2014:12.3.6.3 GR2, §2002:12.2.6.3
      *> GR2): "The on status and the off status of an external
      *> switch may each be associated with a condition-name."
      *> M109A12 has a condition-name for the off status only,
      *> M109A13 one for the on status only. Each is true when the
      *> switch has its status and false when it has the other.
      *> Fails if both phrases are asked for, or if the name of a
      *> lone OFF STATUS phrase is taken for the on status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-M OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW-M TO OFF
           IF SW-OFF
               DISPLAY "OFF NAME, SWITCH OFF: TRUE"
           ELSE
               DISPLAY "OFF NAME, SWITCH OFF: FALSE"
           END-IF
           SET SW-M TO ON
           IF SW-OFF
               DISPLAY "OFF NAME, SWITCH ON: TRUE"
           ELSE
               DISPLAY "OFF NAME, SWITCH ON: FALSE"
           END-IF
           CALL "M109A13"
           STOP RUN.
       END PROGRAM M109A12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-M ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW-M TO OFF
           IF SW-ON
               DISPLAY "ON NAME, SWITCH OFF: TRUE"
           ELSE
               DISPLAY "ON NAME, SWITCH OFF: FALSE"
           END-IF
           SET SW-M TO ON
           IF SW-ON
               DISPLAY "ON NAME, SWITCH ON: TRUE"
           ELSE
               DISPLAY "ON NAME, SWITCH ON: FALSE"
           END-IF
           GOBACK.
       END PROGRAM M109A13.
