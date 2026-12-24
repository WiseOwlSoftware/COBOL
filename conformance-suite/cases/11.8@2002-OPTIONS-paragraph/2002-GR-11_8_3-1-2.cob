      *>--- conformance-case
      *> id: 2002-GR-11_8_3-1-2
      *> rules: [2002-GR-11.8.3-1, 2014-GR-11.9.3-1, 2014-GR-11.9-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.3 GR1 (OPTIONS paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:11.8.3 GR1 draft: an OPTIONS clause reaches contained source
      *> elements, and a contained element's own OPTIONS overrides it.
      *> ARITHMETIC IS STANDARD keeps 32 digits (§2002:8.8.1.3.1.1), so
      *> B*100 + 9 - B*100 is 0: B*100 is 10**32 (33 digits, cut to 32
      *> significant) and + 9 is cut back to 10**32 (8.8.1.3.2).
      *> OUTP: STANDARD; MIDP (no clause) and INNP (contained in MIDP)
      *> inherit it -> 0. NATP is a sibling element specifying STANDARD
      *> through an outer NATIVE: LVL1 NATIVE contains LVL2 STANDARD -> 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
           CALL "MIDP"
           CALL "LVL1"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           CALL "INNP"
           DISPLAY "MIDP RETURNED"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       01 A PIC 9(8).
       01 A-E PIC Z(7)9.
       PROCEDURE DIVISION.
           COMPUTE A = B * 100 + 9 - B * 100
           MOVE A TO A-E
           DISPLAY "INNP " A-E
           EXIT PROGRAM.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL1.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
           CALL "LVL2"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL2.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       01 A PIC 9(8).
       01 A-E PIC Z(7)9.
       PROCEDURE DIVISION.
           COMPUTE A = B * 100 + 9 - B * 100
           MOVE A TO A-E
           DISPLAY "LVL2 " A-E
           EXIT PROGRAM.
       END PROGRAM LVL2.
       END PROGRAM LVL1.
       END PROGRAM OUTP.
