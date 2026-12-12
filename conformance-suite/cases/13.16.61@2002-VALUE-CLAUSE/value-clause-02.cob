      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-value-sr10-f2-cd
      *> rules: [2002-SR-13.16.61.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 (banded FORMATS 1 AND 2) - a format 2
      *> (table) VALUE
      *> subordinate to a REDEFINES entry, in a record under an output
      *> CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 A1 PIC X(4).
           05 A2 REDEFINES A1.
              10 E PIC X OCCURS 4 VALUE "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr10-f2-ws
      *> rules: [2002-SR-13.16.61.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 (banded FORMATS 1 AND 2) - a format 2
      *> (table) VALUE
      *> subordinate to a REDEFINES entry in working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(4).
           05 A2 REDEFINES A1.
              10 E PIC X OCCURS 4 VALUE "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr10-sub-cd
      *> rules: [2002-SR-13.16.61.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 - format 1 VALUE on an entry subordinate
      *> to an entry
      *> containing a REDEFINES clause, in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 A1 PIC X(2).
           05 A2 REDEFINES A1.
              10 A3 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr10-sub-ws
      *> rules: [2002-SR-13.16.61.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 - format 1 VALUE on an entry subordinate
      *> to an entry
      *> containing a REDEFINES clause, in working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2).
           05 A2 REDEFINES A1.
              10 A3 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr12-f1-comp-cd
      *> rules: [2002-SR-13.16.61.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 - a group-level format 1 VALUE on an
      *> alphanumeric group
      *> with a subordinate item not of usage DISPLAY, in a record
      *> under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V12B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  G VALUE SPACES.
           05 G1 PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr12-f1-sync-cd
      *> rules: [2002-SR-13.16.61.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 - a group-level format 1 VALUE whose
      *> subordinate item
      *> is SYNCHRONIZED, in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V12A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  G VALUE SPACES.
           05 G1 PIC X(2) SYNCHRONIZED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr12-f2-comp-ws
      *> rules: [2002-SR-13.16.61.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 (banded FORMATS 1 AND 2) - a group-level
      *> format 2 VALUE
      *> on an alphanumeric group with a subordinate item not of usage
      *> DISPLAY.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V12E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 2 VALUE SPACES FROM (1) TO (2).
              10 E1 PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr12-f2-just-cd
      *> rules: [2002-SR-13.16.61.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 (banded FORMATS 1 AND 2) - a group-level
      *> format 2 VALUE
      *> with a JUSTIFIED subordinate, in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V12C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  T.
           05 E OCCURS 2 VALUE "AB" FROM (1) TO (2).
              10 E1 PIC X(1) JUSTIFIED RIGHT.
              10 E2 PIC X(1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr12-f2-just-ws
      *> rules: [2002-SR-13.16.61.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 (banded FORMATS 1 AND 2) - a group-level
      *> format 2 VALUE
      *> with a JUSTIFIED subordinate, in working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V12D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 2 VALUE "AB" FROM (1) TO (2).
              10 E1 PIC X(1) JUSTIFIED RIGHT.
              10 E2 PIC X(1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr14-cd
      *> rules: [2002-SR-13.16.61.2-14]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR14 - "A data description entry that contains
      *> the VALUE clause shall contain an OCCURS clause or be
      *> subordinate to a data description entry that contains an OCCURS
      *> clause." A1 carries a format 2 (table) VALUE, "A" FROM (1), in a
      *> record description entry under an output CD (§2002:A.1.1.2),
      *> but neither A1 nor the group A above it has an OCCURS clause, so
      *> the entry is refused (COBOL1944). Fails if the compiler accepts
      *> it in the communication section. The accepted format 2 form in
      *> a CD record is g2-value-cd-record-table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V14A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  A.
           05 A1 PIC X VALUE "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr15-decimal-cd
      *> rules: [2002-SR-13.16.61.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR15 - subscript-1 written as a non-integer
      *> literal (1.5),
      *> in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V15A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (1.5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr15-decimal-ws
      *> rules: [2002-SR-13.16.61.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR15 - subscript-1 written as a non-integer
      *> literal (1.5),
      *> in working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V15C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (1.5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
