*>--- conformance-case
*> id: pb846_sort_table_occurs_keys
*> rules: [GR-13.18.38.4-3, SR-14.9.40.3-15, GR-14.9.40.4-18,
*>    GR-14.9.40.4-19, GR-14.9.40.4-21, GR-14.9.40.4-22,
*>    2002-GR-14.8.36.3-17, 2002-GR-14.8.36.3-20, 2014-GR-14.9.36.3-18,
*>    2014-GR-14.9.36.3-21, 2014-GR-14.9.36.3-22, FMT-14.9.40.2,
*>    2014-FMT-14.9.36.1, 2002-FMT-14.8.36.1, 2014-GR-13.18.38.3-3,
*>    FMT-13.18.38.2, 2002-GR-14.8.36.3-2, 2014-GR-14.9.36.3-2, GR-14.9.40.4-2,
*>    2002-GR-13.16.36.3-3, 2002-GR-14.8.36.3-18, 2014-GR-14.9.36.3-19,
*>    2002-GR-14.8.36.3-21, 2014-SR-14.9.36.2-15, 2002-SR-14.8.36.2-15]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.40 SORT Format 2 (table) with the KEY phrase OMITTED. kb/Work PB846.
      *>
      *> §2023:14.9.40.2 — the printed Format 2 (folio 746, RENDERED) BRACKETS the KEY phrase, where Format 1 braces it.
      *> §2023:14.9.40.3 SR15 — "The KEY phrase may be omitted only if the description of the table referenced by
      *>   data-name-2 contains a KEY phrase."
      *> §2023:14.9.40.4 GR21 — "If the KEY phrase is not specified, the sequence is determined by the KEY phrase in the
      *>   data description entry of the table referenced by data-name-2."
      *> §2023:13.18.38.4 GR3 — the OCCURS KEY data-names are "specified in descending order of significance", and each
      *>   carries its own ASCENDING/DESCENDING (§2023:14.9.40.4 GR1's transitivity is the same shape).
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   S=12345         TA (one ASCENDING key TK) loaded 3 1 5 2 4; GR21 sorts on TK ascending.
      *>   M=B1B2B3A1A2A3  TB's OCCURS KEY is DESCENDING KA then ASCENDING KB: KA is the MAJOR key (listed first,
      *>                   GR3), so every B precedes every A; within equal KA, KB ascends. Elements are loaded
      *>                   (KB,KA) = 1A 2B 3A 1B 2A 3B and displayed KA then KB.
      *>   X=A3A2A1B3B2B1  The same table sorted with the statement's OWN key phrase (GR2 — the arm GR21 does not
      *>                   replace): ASCENDING KA, DESCENDING KB. The table's KEY phrase plays no part.
      *> §2023:13.18.38.4 GR3: TB has a DESCENDING and an ASCENDING key, in descending order of significance.
      *> Fails if the second key is taken as the first, or a direction is not kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB846ST.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
*> The sequence is named, so no order rests on the native one.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 TAE OCCURS 5 ASCENDING KEY IS TK INDEXED BY IX.
             10 TK PIC 9.
       01 TB.
          05 TBE OCCURS 6 DESCENDING KEY IS KA ASCENDING KEY IS KB.
             10 KB PIC 9.
             10 KA PIC X.
       01  TK-E1 PIC X.
       01  TK-E2 PIC X.
       01  TK-E3 PIC X.
       01  TK-E4 PIC X.
       01  TK-E5 PIC X.
       01  KB-E1 PIC X.
       01  KB-E2 PIC X.
       01  KB-E3 PIC X.
       01  KB-E4 PIC X.
       01  KB-E5 PIC X.
       01  KB-E6 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "31524" TO TA
           SORT TAE
           MOVE TK (1) TO TK-E1
           MOVE TK (2) TO TK-E2
           MOVE TK (3) TO TK-E3
           MOVE TK (4) TO TK-E4
           MOVE TK (5) TO TK-E5
           DISPLAY "S=" TK-E1 TK-E2 TK-E3 TK-E4 TK-E5
           MOVE "1A2B3A1B2A3B" TO TB
           SORT TBE
           MOVE KB (1) TO KB-E1
           MOVE KB (2) TO KB-E2
           MOVE KB (3) TO KB-E3
           MOVE KB (4) TO KB-E4
           MOVE KB (5) TO KB-E5
           MOVE KB (6) TO KB-E6
           DISPLAY "M=" KA(1) KB-E1 KA(2) KB-E2 KA(3) KB-E3
                   KA(4) KB-E4 KA(5) KB-E5 KA(6) KB-E6
           SORT TBE ON ASCENDING KEY KA DESCENDING KEY KB
           MOVE KB (1) TO KB-E1
           MOVE KB (2) TO KB-E2
           MOVE KB (3) TO KB-E3
           MOVE KB (4) TO KB-E4
           MOVE KB (5) TO KB-E5
           MOVE KB (6) TO KB-E6
           DISPLAY "X=" KA(1) KB-E1 KA(2) KB-E2 KA(3) KB-E3
                   KA(4) KB-E4 KA(5) KB-E5 KA(6) KB-E6
           STOP RUN.
