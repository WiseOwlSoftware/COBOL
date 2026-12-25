      *>--- conformance-case
      *> id: sort-key-variable-occurrence-85-control
      *> rules: [1985-SR-XI.4.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of sort-key-variable-occurrence-85: the key group
      *> contains no variable occurrence data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKVAR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTK85W.TMP".
           SELECT IN1 ASSIGN TO "SRTK85I.DAT".
           SELECT OU1 ASSIGN TO "SRTK85O.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  CNT PIC 9.
           05  KG.
               10  KE PIC X OCCURS 3.
       FD  IN1.
       01  IR PIC X(4).
       FD  OU1.
       01  OR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  WK PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "B1AA" TO IR
           WRITE IR
           CLOSE IN1
           SORT SW ASCENDING KEY KG USING IN1 GIVING OU1
           DISPLAY "DONE".
           STOP RUN.
