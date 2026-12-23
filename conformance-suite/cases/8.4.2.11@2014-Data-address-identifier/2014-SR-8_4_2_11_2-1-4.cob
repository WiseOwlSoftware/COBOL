      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-4
      *> rules: [2014-SR-8.4.2.11.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR1 (Data-address-identifier). A refusal: the
      *> rule forbids line 31 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2784 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1OM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1OM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1O INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PSR1O.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  OREC PIC X(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF OREC.
       END METHOD M.
       END OBJECT.
       END CLASS PSR1O.
