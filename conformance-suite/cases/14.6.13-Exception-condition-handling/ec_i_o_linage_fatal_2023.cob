      *>--- conformance-case
      *> id: ec_i_o_linage_fatal_2023
      *> rules: [GR-14.6.13.1.6-T13.55]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 Table 13: EC-I-O-LINAGE is fatal. The OPEN
      *> raises it and the run unit ends after the declarative, which
      *> the .out shows.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEXCX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT LINAGE IS PG-LEN LINES.
       01 PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 PG-LEN PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN"
           OPEN OUTPUT PRT
           DISPLAY "AFTER OPEN"
           CLOSE PRT
           STOP RUN.
