      *>--- conformance-case
      *> id: pb6679-flag14-national-no-picture_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> pb6679-flag14-national-no-picture: the same program without
      *> the directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6679AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 N USAGE NATIONAL VALUE SPACE.
       01 B USAGE BINARY-LONG VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = N" "
               DISPLAY "ONE NATIONAL SPACE"
           END-IF
           STOP RUN.
