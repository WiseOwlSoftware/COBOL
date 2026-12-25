      *>--- conformance-case
      *> id: GR-8_8_4_2_1-p2-all
      *> rules: [GR-8.8.4.2.1-p2, 2002-GR-8.8.4.1-p1, 2014-GR-8.8.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1. Every kind of simple condition in parentheses, nested, and NOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARSIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE -3.
       01 X PIC X(2) VALUE "A1".
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       01 V PIC 9 VALUE 1.
          88 V1 VALUE 1.
       PROCEDURE DIVISION.
           IF ((N < 0)) DISPLAY "1 T" ELSE DISPLAY "1 F".
           IF NOT ((N < 0)) DISPLAY "2 T" ELSE DISPLAY "2 F".
           IF ((N IS NEGATIVE)) DISPLAY "3 T" ELSE DISPLAY "3 F".
           IF NOT (N IS POSITIVE) DISPLAY "4 T" ELSE DISPLAY "4 F".
           IF (X IS ALPHABETIC) DISPLAY "5 T" ELSE DISPLAY "5 F".
           IF NOT ((X IS NUMERIC)) DISPLAY "6 T" ELSE DISPLAY "6 F".
           IF ((B1)) DISPLAY "7 T" ELSE DISPLAY "7 F".
           IF (B0) DISPLAY "8 T" ELSE DISPLAY "8 F".
           IF NOT (B0) DISPLAY "9 T" ELSE DISPLAY "9 F".
           IF ((V1)) DISPLAY "10 T" ELSE DISPLAY "10 F".
           CALL "PARSUB" AS NESTED USING OMITTED.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING OPTIONAL A.
           IF ((A IS OMITTED)) DISPLAY "11 T" ELSE DISPLAY "11 F".
           IF NOT (A IS OMITTED) DISPLAY "12 T" ELSE DISPLAY "12 F".
           GOBACK.
       END PROGRAM PARSUB.
       END PROGRAM PARSIMP.
