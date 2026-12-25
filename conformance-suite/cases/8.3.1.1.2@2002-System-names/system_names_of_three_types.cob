      *>--- conformance-case
      *> id: system_names_of_three_types
      *> rules: [2002-GR-8.3.1.1.2-p3, 2014-GR-8.3.1.1.2-p3,
      *>    GR-8.3.2.3.1-p3, 2002-FMT-12.2.6.1,
      *>    2002-SR-12.2.6.2-8, 2014-SR-12.3.6.2-8,
      *>    SR-12.3.7.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2 p3: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-name,
      *> and switch-name."
      *> The legal form beside the refusals feature_name_in_a_switch_
      *> entry and device_name_in_a_switch_entry: a name of each type
      *> has the entry of its own type, all three in one paragraph,
      *> and serves the statement of that type. The switch-name alone
      *> has ON STATUS and OFF STATUS, its status is set and tested;
      *> WRITE uses the feature and DISPLAY the device. What the
      *> feature does to the page is the implementor's and is not
      *> shown.
      *> Fails if a name is refused in the entry of its own type, or
      *> if a statement takes it for a name of another type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSTYPES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS OUT-DEV
           SUITE-FEATURE IS TOP-LINE
           SUITE-SWITCH IS SW ON STATUS IS SW-ON
               OFF STATUS IS SW-OFF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SYSTYPES.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DEVICE" UPON OUT-DEV
           SET SW TO ON
           IF SW-ON DISPLAY "SWITCH ON" END-IF
           SET SW TO OFF
           IF SW-OFF DISPLAY "SWITCH OFF" END-IF
           OPEN OUTPUT F
           MOVE "ABCDE" TO R
           WRITE R AFTER ADVANCING TOP-LINE
           IF FS (1:1) = "0" DISPLAY "FEATURE"
           ELSE DISPLAY "NOT WRITTEN" END-IF
           CLOSE F
           STOP RUN.
