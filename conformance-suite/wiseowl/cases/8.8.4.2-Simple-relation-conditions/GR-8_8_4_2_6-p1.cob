      *>--- conformance-case
      *> id: GR-8_8_4_2_6-p1
      *> rules: [GR-8.8.4.2.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.6. An alphanumeric operand against a national one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNAT-S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X VALUE "A".
       01 XB PIC X VALUE "B".
       01 NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
           IF XA < XB
               DISPLAY "AN A<B"
           ELSE
               DISPLAY "AN A>B"
           END-IF
           IF XA < NB
               DISPLAY "MIXED A<B"
           ELSE
               DISPLAY "MIXED A>B"
           END-IF
           STOP RUN.
