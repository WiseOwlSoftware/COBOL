      *>--- conformance-case
      *> id: r85_sync_abbreviates_synchronized
      *> rules: [1985-SR-VI.5.13.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.13.3 SR2: "SYNC is an abbreviation for
      *> SYNCHRONIZED."
      *> Two groups differ in that word alone, so the two occupy the
      *> same number of character positions and hold their values the
      *> same way, whatever positions the implementor adds for the
      *> alignment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85SY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           02  A1 PIC X VALUE "A".
           02  B1 PIC S9(4) COMPUTATIONAL SYNC LEFT VALUE 1234.
           02  C1 PIC X VALUE "C".
           02  D1 PIC S9(4) COMPUTATIONAL SYNC VALUE -7.
       01  G2.
           02  A2 PIC X VALUE "A".
           02  B2 PIC S9(4) COMPUTATIONAL SYNCHRONIZED LEFT
               VALUE 1234.
           02  C2 PIC X VALUE "C".
           02  D2 PIC S9(4) COMPUTATIONAL SYNCHRONIZED VALUE -7.
       01  N1 PIC 99 VALUE 0.
       01  N2 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       M.
           INSPECT G1 TALLYING N1 FOR CHARACTERS.
           INSPECT G2 TALLYING N2 FOR CHARACTERS.
           IF N1 = N2 DISPLAY "SAME SIZE"
           ELSE DISPLAY "SIZE DIFFERS".
           IF B1 = 1234 AND D1 = -7 DISPLAY "SYNC HOLDS".
           IF B2 = 1234 AND D2 = -7 DISPLAY "SYNCHRONIZED HOLDS".
           STOP RUN.
