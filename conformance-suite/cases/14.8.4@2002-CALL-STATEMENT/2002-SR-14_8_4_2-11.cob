      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-11
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_4_2-11-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR11 (CALL statement). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1679 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.4.2 SR11: an identifier-2 passed BY REFERENCE shall
      *> be neither a strongly-typed group item nor a data item of class
      *> object or pointer. P is USAGE POINTER (class pointer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR11C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
<<         CALL "SR11S" USING BY REFERENCE P
           IF P = ADDRESS OF X DISPLAY "P KEPT" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR11S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LX PIC X(4) BASED.
       PROCEDURE DIVISION USING LP.
           SET ADDRESS OF LX TO LP
           DISPLAY "LX=" LX
           SET LP TO NULL
           GOBACK.
       END PROGRAM SR11S.
       END PROGRAM SR11C.
