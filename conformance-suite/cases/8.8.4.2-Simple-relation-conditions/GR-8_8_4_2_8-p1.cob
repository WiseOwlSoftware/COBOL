      *>--- conformance-case
      *> id: GR-8_8_4_2_8-p1
      *> rules: [GR-8.8.4.2.8-p1, 2002-GR-8.8.4.1.1.7-p1,
      *>    2014-GR-8.8.4.1.1.7-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.8. Boolean operands of bit, national and display usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB PIC 1(4) USAGE BIT VALUE B"1010".
       01 BN PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 B2 PIC 1(3) VALUE B"101".
       PROCEDURE DIVISION.
           IF BN = BB DISPLAY "A-EQ" ELSE DISPLAY "A-NE".
           IF BN = B2 DISPLAY "B-EQ" ELSE DISPLAY "B-NE".
           IF B"1011" = BN DISPLAY "C-EQ" ELSE DISPLAY "C-NE".
           STOP RUN.
