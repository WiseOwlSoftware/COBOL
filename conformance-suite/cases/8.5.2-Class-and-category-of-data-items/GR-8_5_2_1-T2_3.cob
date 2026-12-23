      *>--- conformance-case
      *> id: GR-8_5_2_1-T2_3
      *> rules: [GR-8.5.2.1-T2.3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1. Table 2: a display and a bit boolean item compare.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(4) USAGE BIT VALUE B"1010".
       01 C PIC 1(2) USAGE BIT VALUE B"10".
       01 D PIC 1(4) USAGE BIT VALUE B"1000".
       PROCEDURE DIVISION.
           IF A = B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           IF C = D
               DISPLAY "PADDED EQUAL"
           ELSE
               DISPLAY "PADDED UNEQUAL"
           END-IF
           STOP RUN.
