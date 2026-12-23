      *>--- conformance-case
      *> id: GR-8_3_2_3_5-p1
      *> rules: [GR-8.3.2.3.5-p1]
      *> accept: {from: 2002}
      *> stdin: GR-8_3_2_3_5-p1.in
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.3.5: device-names identify the input and output devices
      *> of ACCEPT and DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEVIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV
           SYSERR IS ERR-DEV
           SYSIN IS IN-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT W FROM IN-DEV
           DISPLAY "READ " W UPON OUT-DEV
           DISPLAY "NOT ON STANDARD OUTPUT" UPON ERR-DEV
           STOP RUN.
