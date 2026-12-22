      *>--- conformance-case
      *> id: 2014-GR-9_1_12_5-5
      *> rules: [2014-GR-9.1.12.5-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.12.5 GR5 (I-O status). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIR37.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "."
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S1.
           SELECT FR ASSIGN TO "."
               ORGANIZATION IS RELATIVE FILE STATUS IS S2.
           SELECT FX ASSIGN TO "."
               ORGANIZATION IS INDEXED RECORD KEY IS XK
               FILE STATUS IS S3.
           SELECT FC ASSIGN TO "dir37.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S4.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 QR PIC X(4).
       FD FR.
       01 RR PIC X(4).
       FD FX.
       01 XR.
          05 XK PIC X(4).
       FD FC.
       01 CR PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 S4 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FQ.
           DISPLAY "SEQUENTIAL " S1.
           OPEN OUTPUT FR.
           DISPLAY "RELATIVE " S2.
           OPEN OUTPUT FX.
           DISPLAY "INDEXED " S3.
           OPEN OUTPUT FC.
           DISPLAY "CONTROL " S4.
           CLOSE FC.
           STOP RUN.
