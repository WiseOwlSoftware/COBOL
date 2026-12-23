      *>--- conformance-case
      *> id: 2014-SR-14_9_37_2-3
      *> rules: [2014-SR-14.9.37.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.37.2 SR3 (START statement). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0862 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IR.
          05 IK PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           START IXF KEY IS NOT = IK
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           STOP RUN.
