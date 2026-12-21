      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-11
      *> rules: [2002-SR-13.16.42.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR11 (REDEFINES clause). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * §2002:13.16.42.2 SR11: the redefinition B shall follow A
      * "without intervening entries that define new storage areas".
      * C (new storage) stands between A and B in a record under an
      * output CD: B REDEFINES A is refused. Control: -cd-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11CDN.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC X(2).
           05 C PIC X.
           05 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
