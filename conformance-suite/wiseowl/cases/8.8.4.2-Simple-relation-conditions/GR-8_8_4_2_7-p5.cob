      *>--- conformance-case
      *> id: GR-8_8_4_2_7-p5
      *> rules: [GR-8.8.4.2.7-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7. An alphabetic operand under a locale sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCALPHA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-SEQ.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A(5) VALUE "apple".
       01 A2 PIC A(5) VALUE "Zebra".
       01 X2 PIC X(5) VALUE "Zebra".
       PROCEDURE DIVISION.
           IF A1 < A2 DISPLAY "AA LESS" ELSE DISPLAY "AA NOT LESS".
           IF A1 < X2 DISPLAY "AX LESS" ELSE DISPLAY "AX NOT LESS".
           IF X2 > A1 DISPLAY "XA GT" ELSE DISPLAY "XA NOT GT".
           STOP RUN.
