      *>--- conformance-case
      *> id: GR-8_8_4_2_5-p2
      *> rules: [GR-8.8.4.2.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.5. An integer literal of unequal length against alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1-S8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NI PIC 9(3) USAGE NATIONAL VALUE 12.
       01 NV PIC N(3) VALUE N"012".
       01 N5 PIC N(5) VALUE N"12".
       PROCEDURE DIVISION.
           IF 12 = NV DISPLAY "A-EQ" ELSE DISPLAY "A-NE".
           IF 012 = NV DISPLAY "B-EQ" ELSE DISPLAY "B-NE".
           IF 12 = N5 DISPLAY "C-EQ" ELSE DISPLAY "C-NE".
           IF NI = NV DISPLAY "D-EQ" ELSE DISPLAY "D-NE".
           IF NI = N5 DISPLAY "E-EQ" ELSE DISPLAY "E-NE".
           STOP RUN.
