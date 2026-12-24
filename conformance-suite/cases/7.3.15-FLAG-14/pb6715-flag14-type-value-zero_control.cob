      *>--- conformance-case
      *> id: pb6715-flag14-type-value-zero_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> pb6715-flag14-type-value-zero: the same program without the
      *> directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6715AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE-T TYPEDEF PIC ZZ9.99.
       01 W.
<<        05 E TYPE NE-T VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" E "]"
           STOP RUN.
