      *>--- conformance-case
      *> id: GR-12_3_7_4-2
      *> rules: [GR-12.3.7.4-2, GR-8.3.2.2.4-p1, SR-8.8.4.6.1-p1,
      *>    GR-8.4.4.1-p3, SR-8.4.4.3-1, 2014-GR-12.3.6.3-2,
      *>    2014-SR-8.8.4.1.5-p1, 2002-GR-12.2.6.3-2,
      *>    2002-SR-8.8.4.1.5-p1, 2014-FMT-12.3.6.1, FMT-12.3.7.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR2: "The on status and the off status of an
      *> external switch may each be associated with a
      *> condition-name", by which the status is read. Which status
      *> the switch has when the program begins is the implementor's;
      *> it is one of the two, so exactly one condition-name is true.
      *> SWSTATC has the condition-names without a mnemonic-name, as
      *> the general format allows (§2014:12.3.6.1).
      *> SWSTATD associates a condition-name with the off status alone:
      *> it is false when SET has turned the switch on, and true when
      *> SET has turned it off.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSTAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-ONE
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW1-ON
               ADD 1 TO WS-COUNT
           END-IF
           IF SW1-OFF
               ADD 1 TO WS-COUNT
           END-IF
           IF WS-COUNT = 1
               DISPLAY "EXACTLY ONE STATUS"
           ELSE
               DISPLAY "BAD STATUS COUNT"
           END-IF
           IF (SW1-ON AND NOT SW1-OFF)
              OR (SW1-OFF AND NOT SW1-ON)
               DISPLAY "ON AND OFF EXCLUSIVE"
           ELSE
               DISPLAY "NOT EXCLUSIVE"
           END-IF
           CALL "SWSTATC"
           CALL "SWSTATD"
           STOP RUN.
       END PROGRAM SWSTAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSTATC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH ON STATUS IS C-ON OFF STATUS IS C-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF (C-ON AND NOT C-OFF) OR (C-OFF AND NOT C-ON)
               DISPLAY "CONDITION-NAMES ALONE"
           ELSE
               DISPLAY "CONDITION-NAMES ALONE NOT EXCLUSIVE"
           END-IF
           GOBACK.
       END PROGRAM SWSTATC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSTATD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-D OFF STATUS IS D-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW-D TO ON
           IF D-OFF
               DISPLAY "SET ON: OFF"
           ELSE
               DISPLAY "SET ON: NOT OFF"
           END-IF
           SET SW-D TO OFF
           IF D-OFF
               DISPLAY "SET OFF: OFF"
           ELSE
               DISPLAY "SET OFF: NOT OFF"
           END-IF
           GOBACK.
       END PROGRAM SWSTATD.
