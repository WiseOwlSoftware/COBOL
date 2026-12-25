      *>--- conformance-case
      *> id: move-space-to-a-later-receiver-85-control
      *> rules: [1985-GR-VI.6.19.4-2, 1985-GR-VI.6.19.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of move-space-to-a-later-receiver-85: both
      *> receiving items are alphanumeric and are filled with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "AAA".
       01  B PIC X(3) VALUE "BBB".
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACE TO A B.
           DISPLAY "[" A B "]".
           STOP RUN.
