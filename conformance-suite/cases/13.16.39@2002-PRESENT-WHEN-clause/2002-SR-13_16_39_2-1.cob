      *>--- conformance-case
      *> id: 2002-SR-13_16_39_2-1
      *> rules: [2002-SR-13.16.39.2-1, 2014-SR-13.18.41.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item." The legal side:
      *> two items of a group that is not strongly typed have a PRESENT
      *> WHEN clause, and the program is accepted. The clause does not
      *> change what DISPLAY shows of the group. The test
      *> 2002-SR-13_16_39_2-1-2 holds the refusal of the clause in a
      *> strongly-typed group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SW                PIC 9 VALUE 1.
       01  GRP.
           05 F1 PIC X(3) VALUE "ONE"
              PRESENT WHEN SW = 1.
           05 F2 PIC X(3) VALUE "TWO"
              PRESENT WHEN SW = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY GRP
           STOP RUN.
