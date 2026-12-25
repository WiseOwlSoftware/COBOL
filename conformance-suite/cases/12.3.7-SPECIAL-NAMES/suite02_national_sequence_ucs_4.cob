      *>--- conformance-case
      *> id: suite02_national_sequence_ucs_4
      *> rules: [2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR7 f) (§2014:12.3.6.3 GR7 and §2002:12.2.6.3
      *> GR7 the same): the sequence of UCS-4 "is defined by the order
      *> in which characters appear in ISO/IEC 10646".
      *> The national program collating sequence is REV, a A 1. A table
      *> sorted by it is aA1. Sorted by the alphabet UCS it has the
      *> order of ISO/IEC 10646: 1 (0031), A (0041), a (0061). Fails if
      *> UCS-4 takes the program collating sequence, or another order
      *> of digits and letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AUC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REV.
       SPECIAL-NAMES.
           ALPHABET REV FOR NATIONAL IS N"a" N"A" N"1"
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC N OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"A" TO E (1)
           MOVE N"1" TO E (2)
           MOVE N"a" TO E (3)
           SORT E ON ASCENDING KEY E
           IF E (1) = N"a" AND E (2) = N"A" AND E (3) = N"1"
               DISPLAY "PROGRAM SEQUENCE aA1"
           ELSE DISPLAY "PROGRAM SEQUENCE WRONG" END-IF
           SORT E ON ASCENDING KEY E
               COLLATING SEQUENCE FOR NATIONAL IS UCS
           IF E (1) = N"1" AND E (2) = N"A" AND E (3) = N"a"
               DISPLAY "UCS-4 SEQUENCE 1Aa"
           ELSE DISPLAY "UCS-4 SEQUENCE WRONG" END-IF
           STOP RUN.
