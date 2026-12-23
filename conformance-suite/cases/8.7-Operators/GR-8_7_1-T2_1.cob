      *>--- conformance-case
      *> id: GR-8_7_1-T2_1
      *> rules: [GR-8.7.1-T2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.1 (GR-8.7.1-T2.1): "+ | The effect of
      *> multiplication by the numeric literal +1"
      *> Unary plus is multiplication by +1: a sign change or a drop
      *> of the operand prints another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLUS-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -5.
       01 R PIC S9(3) VALUE 0.
       01 E PIC -ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = + A
           MOVE R TO E
           DISPLAY E
           COMPUTE R = + (2 - 7) * 3
           MOVE R TO E
           DISPLAY E
           COMPUTE R = + 4
           MOVE R TO E
           DISPLAY E
           STOP RUN.
