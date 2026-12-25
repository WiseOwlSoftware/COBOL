      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-2-control
      *> rules: [2002-SR-12.3.4.6.2-2, 2014-SR-12.4.4.6.2-2,
      *>    SR-12.4.5.7.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_3_4_6_2-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSR2K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "COLSR2K.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
