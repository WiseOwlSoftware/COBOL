      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-4
      *> rules: [2002-SR-14.8.23.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR4 (MERGE statement). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "SRTWK".
           SELECT IN1 ASSIGN TO "IN1DAT".
           SELECT IN2 ASSIGN TO "IN2DAT".
           SELECT OUT1 ASSIGN TO "OUTDAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05  SRT-KEY  PIC X(4).
           05  SRT-DATA PIC X(4).
       FD  IN1.
       01  IN1-REC PIC X(8).
       FD  IN2.
       01  IN2-REC PIC X(8).
       FD  OUT1.
       01  OUT1-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(4).
       PROCEDURE DIVISION.
           MERGE SRT ON ASCENDING KEY WS-KEY
               USING IN1 IN2 GIVING OUT1.
           STOP RUN.
