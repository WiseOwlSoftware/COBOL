      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-16-2
      *> rules: [SR-14.9.39.3-16, 2014-SR-14.9.35.2-16,
      *>    2002-SR-14.8.35.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_35_2-16-2-control
      *> source-format: fixed
      *> requires: [A.4.2]
      *>---
      *> §2023:14.9.39.3 SR16. The marked SET statement specifies
      *> HIGHLIGHT and LOWLIGHT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRSETHL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01  SCR.
           05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM W.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET SCR-F ATTRIBUTE HIGHLIGHT ON LOWLIGHT ON
           DISPLAY "DONE"
           STOP RUN.
