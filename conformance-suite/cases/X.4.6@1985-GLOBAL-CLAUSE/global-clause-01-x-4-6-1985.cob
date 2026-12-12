      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf32_03
      *> rules: [1985-FMT-X.4.6.2]
      *> accept: [85]
      *>---
      *> §1985:X.4.6.2 - the GLOBAL clause general format, IS GLOBAL,
      *> with the optional IS written (G1) and omitted (G2), placed
      *> before and after the PICTURE clause, on level-01 entries of
      *> the Working-Storage Section (§1985:X.4.6.3 SR1). The program
      *> must translate at 85 (a refusal of either spelling rejects
      *> legal source). §1985:X.4.6.4 GR2: the contained program
      *> references both names without describing them again; line N
      *> fails if it does not see the container's values, line O if
      *> its stores did not reach the container's items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1  IS GLOBAL PIC 9(3) VALUE 7.
       01  G2  PIC X(3) VALUE "ABC" GLOBAL.
       01  G1-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           CALL "BF32N03".
           MOVE G1 TO G1-E
           DISPLAY "O G1=" G1-E " G2=" G2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF32N03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1-E PIC ZZ9.
       PROCEDURE DIVISION.
       N1.
           MOVE G1 TO G1-E
           DISPLAY "N G1=" G1-E " G2=" G2.
           ADD 1 TO G1.
           MOVE "XYZ" TO G2.
           EXIT PROGRAM.
       END PROGRAM BF32N03.
       END PROGRAM G85BF3203.
      *>--- test
      *> id: g85_y93
      *> rules: [1985-GR-X.4.6.4-3]
      *> portable: unverified
      *>---
      *> §1985:X.4.6.4 GR3 (cite.py --check OK): "If the GLOBAL clause is
      *> used in a data description entry which contains the REDEFINES
      *> clause, it is only the subject of that REDEFINES clause which
      *> possesses the global attribute." A refusal: WS-A is the object
      *> of REDEFINES, not its subject, so it is not a global name, and
      *> the contained program G85Y93B, which does not describe it, has
      *> no WS-A to reference (line DISPLAY WS-A). The positive half
      *> (WS-B is global) is pb1523_global_fd_records_and_redefiners.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Y93.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(4) VALUE "1234".
       01  WS-B    REDEFINES WS-A GLOBAL PIC X(4).
       PROCEDURE DIVISION.
       P1.
           CALL "G85Y93B".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Y93B.
       PROCEDURE DIVISION.
       P2.
           DISPLAY WS-B.
           DISPLAY WS-A.
           EXIT PROGRAM.
       END PROGRAM G85Y93B.
       END PROGRAM G85Y93.
      *>--- test
      *> id: 1985-SR-X_4_6_3-1
      *> rules: [1985-SR-X.4.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.4.6.3 SR1 (THE GLOBAL CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLOBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  ITEM-B GLOBAL PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ITEM-B.
           STOP RUN.
      *>--- test
      *> id: pb6010-cd-record-global-85
      *> rules: [1985-SR-X.4.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6010 - §1985:X.4.6.3 SR1 "The GLOBAL clause may be specified only in data
      *> description entries whose level-number is 01 in the File Section or the Working-Storage
      *> Section, file description entries, or report description entries." A GLOBAL record of
      *> the communication section is refused citing that rule (it cited X.4.3.3 SR4, the level alone).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6010CD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC GLOBAL PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: g85_x01
      *> rules: [1985-SR-X.4.6.3-2]
      *> portable: unverified
      *>---
      *> §1985:X.4.6.3 SR2 (THE GLOBAL CLAUSE). A refusal: "In the same
      *> Data Division, the data description entries for any two data
      *> items for which the same data-name is specified must not
      *> include the GLOBAL clause." Lines 5 and 6 of the program below
      *> both describe G85X01-ITEM with the GLOBAL clause in one
      *> Working-Storage Section; WiseOwl refuses line 6 at 85 with
      *> COBOL6862. A compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G85X01-ITEM GLOBAL PIC X VALUE "A".
       01  G85X01-ITEM GLOBAL PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ACCEPTED".
           STOP RUN.
