      *>--- conformance-case
      *> id: national_group_compared_in_the_national_sequence
      *> rules: [GR-8.8.4.2.1-p5, 2014-GR-8.8.4.1.1-p4,
      *>    2002-GR-8.8.4.1.1-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1 (§2014:8.8.4.1.1, §2023:8.8.4.2.1): for
      *> comparison, a national group item "shall be treated as an
      *> elementary national data item".
      *> The alphanumeric program collating sequence puts B before A;
      *> the national one is that of UCS-4, with A before B. Line 1:
      *> two alphanumeric items follow the first. Line 2: two national
      *> groups follow the second; compared as alphanumeric groups they
      *> would follow the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1NATGR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS REV
               FOR NATIONAL IS UCS.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "A".
       01  X2 PIC X VALUE "B".
       01  N1 GROUP-USAGE NATIONAL.
           05  M1 PIC N VALUE N"A".
       01  N2 GROUP-USAGE NATIONAL.
           05  M2 PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X1 < X2 DISPLAY "ALPHANUMERIC: A FIRST"
           ELSE DISPLAY "ALPHANUMERIC: B FIRST" END-IF
           IF N1 < N2 DISPLAY "NATIONAL: A FIRST"
           ELSE DISPLAY "NATIONAL: B FIRST" END-IF
           STOP RUN.
