*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb397-stop-not-last
*> rules: [SR-14.9.42.3-1]
*> portable: unverified
*>---
*> kb/Work PB397 - ISO/IEC 1989:2023 14.9.42.3 SR1: "The STOP statement shall be specified only as the last
*> statement in any discreet block of code." No edition qualifier, so all four editions refuse. The block here is
*> the THEN phrase of an IF (docs/CONFORMANCE.md D-SEQ reads a "discreet block" as a consecutive sequence of
*> imperative statements): STOP RUN is followed by a DISPLAY in the same phrase, which can never execute.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-A = 1 STOP RUN DISPLAY "IN-IF" END-IF.
*>--- test
*> id: pb169-status-index-name
*> rules: [SR-14.9.42.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.38.3 syntax rule 7 closes the contexts that may reference an
      *> index-name to five - a subscript, PERFORM VARYING, SEARCH VARYING, SET,
      *> and an operand in a relation condition. The termination-status phrase is
      *> not among them, and 8.4.3.1.2 makes an index-name not an identifier, so
      *> 14.9.42.3 SR2's identifier-1 cannot be one either. The R16 screen for
      *> exactly this rule already existed and was simply not applied here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC X OCCURS 3 TIMES INDEXED BY WS-IX.
       PROCEDURE DIVISION.
       MAIN.
           SET WS-IX TO 2
           STOP RUN WITH ERROR STATUS WS-IX.
*>--- test
*> id: pb217-status-bit-group
*> rules: [SR-14.9.42.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.42.3 SR2: "Identifier-1 shall reference an integer data item or
      *> a data item with usage display or usage national." A BIT group is
      *> "treated as though it were an elementary data item of usage bit and
      *> class and category boolean described with PICTURE 1(m)" (13.18.29.4
      *> GR1 b) - usage BIT is none of SR2's three descriptions.
      *> The companions are the shapes SR2 DOES admit and this screen used to
      *> reject: a GROUP-USAGE NATIONAL group, which 13.18.29.4 GR2 b makes an
      *> item of usage national, and an ALPHANUMERIC group, which 8.5.2.1 makes
      *> an item of usage display - "An alphanumeric group item is treated as
      *> though it had a usage of display" (both in StopGobackExitCodeTests).
      *> Reading the ONE 8.5.2.1 usage reader (ItemCategory.UsageOf) settles
      *> every group kind: national and alphanumeric admitted, BIT rejected
      *> here, and the strongly-typed / variable-length groups 3.11 excludes
      *> from "alphanumeric group item" rejected by
      *> pb411-status-strongly-typed-group.
      *> kb/Work PB217, PB411.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB217N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BITGRP GROUP-USAGE IS BIT.
          05 WS-B PIC 1(8) USAGE BIT VALUE B"00000111".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN WITH ERROR STATUS WS-BITGRP.
*>--- test
*> id: pb169-status-zero-length-literal
*> rules: [SR-14.9.42.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.42.3 syntax rule 4: "Literal-1 shall not be a zero-length
      *> literal." Unenforced at both verbs before kb/Work PB169 - the operand
      *> went through the ARITHMETIC funnel, whose rule (8.8.1.1) does not
      *> govern this position at all, so the position's own three rules were
      *> never asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN WITH ERROR STATUS "".
