      *>--- conformance-case
      *> id: g2obj01_object_computer_contained
      *> rules: [2002-GR-12.2.5.3-1, 2014-GR-12.3.3-1,
      *>    2014-GR-12.3.5.3-1, 2014-GR-12.3-p1, 2014-FMT-12.3.5.1,
      *>    2002-FMT-12.2.5.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.3 GR1 - "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the source unit in which they are
      *> explicitly or implicitly specified and to any source unit
      *> contained within that source unit."
      *>   cite.py --check "§2002:12.2.5.3 GR1" "All clauses of the
      *>   OBJECT-COMPUTER paragraph apply to the source unit in which
      *>   they are explicitly or implicitly specified and to any
      *>   source unit contained within that source unit" -> OK
      *> G2OBJ01 specifies PROGRAM COLLATING SEQUENCE IS REV,
      *> ALPHABET REV IS "B" "A" ALSO "C". (CHARACTER
      *> CLASSIFICATION is not used: its effect rests on a locale,
      *> which the implementor supplies.) G2OBJ1A is
      *> contained in it and G2OBJ1B in G2OBJ1A; neither may have a
      *> configuration section (§2002:12.2.2 SR1), so each has the
      *> clauses only through GR1. Each unit runs the same two legs.
      *> REL - "A" > "B" under REV: §2002:12.2.6.3 GR7k puts "B" at
      *>   position 1 and "A" with "C" at 2 ("in ascending
      *>   sequence"), every
      *>   other character after them; §2002:12.2.5.3 GR11a uses
      *>   the program collating sequence for the relation, so the
      *>   condition is true (native order would make it false).
      *> 88  - C = "A" against 88 VALUE "C": under REV "A" and "C"
      *>   have one position (ALSO), so they are equal (GR11 b); the
      *>   condition is true (native order makes it false).
      *> Derived output:
      *>   L0-REL=REV L0-88=REV  (G2OBJ01, own clauses)
      *>   L1-REL=REV L1-88=REV  (directly contained, GR1)
      *>   L2-REL=REV L2-88=REV  (indirectly contained, GR1)
      *> one value per line. A compiler that applied the clause to
      *> its own unit only would print NAT on the L1/L2 lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A" ALSO "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "A".
          88 IS-C VALUE "C".
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L0-REL=REV"
           ELSE DISPLAY "L0-REL=NAT".
           IF IS-C DISPLAY "L0-88=REV"
           ELSE DISPLAY "L0-88=NAT".
           CALL "G2OBJ1A".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ1A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "A".
          88 IS-C VALUE "C".
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L1-REL=REV"
           ELSE DISPLAY "L1-REL=NAT".
           IF IS-C DISPLAY "L1-88=REV"
           ELSE DISPLAY "L1-88=NAT".
           CALL "G2OBJ1B".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "A".
          88 IS-C VALUE "C".
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L2-REL=REV"
           ELSE DISPLAY "L2-REL=NAT".
           IF IS-C DISPLAY "L2-88=REV"
           ELSE DISPLAY "L2-88=NAT".
           GOBACK.
       END PROGRAM G2OBJ1B.
       END PROGRAM G2OBJ1A.
       END PROGRAM G2OBJ01.
