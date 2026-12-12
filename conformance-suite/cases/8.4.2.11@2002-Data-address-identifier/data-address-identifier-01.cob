      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5606-address-of-communication-item
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5606. §2002:8.4.2.11.2 SR1: "Identifier-1 shall reference a
      *> data item defined in the file section, working-storage section,
      *> local-storage section, or linkage section." A1 is described in the
      *> record of a CD, in the communication section, so ADDRESS OF A1 is
      *> refused (COBOL2785). Control: pb5606-address-of-section-list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P   USAGE POINTER.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A1 PIC X(3).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF A1.
           STOP RUN.
      *>--- test
      *> id: pb5606-address-of-section-list
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5606. §2002:8.4.2.11.2 SR1: "Identifier-1 shall reference a
      *> data item defined in the file section, working-storage section,
      *> local-storage section, or linkage section." The communication
      *> section is not one of the four, so ADDRESS OF a working-storage item
      *> is legal in a program that also has a CD, and ADDRESS OF an item of
      *> a CD's record is refused (pb5606-address-of-communication-item, the
      *> same program with the operand moved into the CD record). Why it can
      *> fail: the working-storage operand is refused for the CD beside it,
      *> or the address is not a live pointer (NULL is displayed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P   USAGE POINTER.
       01  W1  PIC X(3).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A1 PIC X(3).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF W1.
           IF P = NULL DISPLAY "NULL" ELSE DISPLAY "SET".
           GOBACK.
       END PROGRAM PB5606A.
      *>--- test
      *> id: pb5705-address-of-strong-group-own-type
      *> rules: [2002-SR-8.4.2.11.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5705. §2002:8.4.2.11.2 SR4: "If identifier-1 references a
      *> strongly-typed group item, identifier-1 shall be defined with a TYPE
      *> clause referencing a type declaration described with the STRONG
      *> phrase." S and its subgroup G each carry their own TYPE clause, so
      *> ADDRESS OF either is legal; the same program with the operand a group
      *> that has no TYPE clause of its own is refused
      *> (pb5705-address-of-strong-subgroup-no-type). Why it can fail: the
      *> new refusal also catches a subgroup that has its own TYPE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5705A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-IN IS TYPEDEF STRONG.
           05 T-A PIC X(4).
       01  T-REC IS TYPEDEF STRONG.
           05 T-X PIC X(2).
           05 T-G TYPE T-IN.
       01  S TYPE T-REC.
       PROCEDURE DIVISION.
           IF ADDRESS OF S NOT = NULL DISPLAY "S-SET".
           IF ADDRESS OF T-G OF S NOT = NULL DISPLAY "G-SET".
           GOBACK.
       END PROGRAM PB5705A.
      *>--- test
      *> id: pb5705-address-of-strong-subgroup-no-type
      *> rules: [2002-SR-8.4.2.11.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5705. §2002:8.4.2.11.2 SR4: "If identifier-1 references a
      *> strongly-typed group item, identifier-1 shall be defined with a TYPE
      *> clause referencing a type declaration described with the STRONG
      *> phrase." T-G is a group subordinate to the strong record S and has no
      *> TYPE clause of its own, so ADDRESS OF T-G OF S is refused (COBOL2785).
      *> Control: pb5705-address-of-strong-group-own-type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5705B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC IS TYPEDEF STRONG.
           05 T-X PIC X(2).
           05 T-G.
              10 T-A PIC X(4).
       01  S TYPE T-REC.
       PROCEDURE DIVISION.
           IF ADDRESS OF T-G OF S NOT = NULL DISPLAY "ADDR-TAKEN".
           STOP RUN.
