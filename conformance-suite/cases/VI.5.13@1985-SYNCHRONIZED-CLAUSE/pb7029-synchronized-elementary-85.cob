      *>--- conformance-case
      *> id: pb7029-synchronized-elementary-85
      *> rules: [1985-SR-VI.5.13.3-1, 1985-SR-VI.5.13.3-2]
      *> accept: [85]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.13.3 SR1, "This clause may only appear with an elementary item", and SR2, "SYNC is an
      *> abbreviation for SYNCHRONIZED". The clause is written on elementary items only, both spellings,
      *> with LEFT, with RIGHT and with neither, in a group of mixed usages; the groups carry no SYNC.
      *> The slack positions the clause may add are the implementor's (§1985:VI.5.13.4 GR2), so no byte
      *> offset is read; each item must still hold and return its value, and moving through the group
      *> must not disturb the neighbours. Expected: the four items equal 1234, 56, 7 and "AB", in
      *> that order, after being set, with the alphanumeric neighbour unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SY-REC.
           05  SY-CH PIC X(2) VALUE "AB".
           05  SY-A PIC S9(4) COMP SYNCHRONIZED.
           05  SY-CH2 PIC X VALUE "C".
           05  SY-B PIC S9(2) BINARY SYNC LEFT.
           05  SY-CH3 PIC X VALUE "D".
           05  SY-C PIC S9 COMPUTATIONAL SYNCHRONIZED RIGHT.
       PROCEDURE DIVISION.
       P1.
           MOVE 1234 TO SY-A.
           MOVE 56 TO SY-B.
           MOVE 7 TO SY-C.
           IF SY-A = 1234 DISPLAY "SY-A OK" ELSE DISPLAY "SY-A BAD".
           IF SY-B = 56 DISPLAY "SY-B OK" ELSE DISPLAY "SY-B BAD".
           IF SY-C = 7 DISPLAY "SY-C OK" ELSE DISPLAY "SY-C BAD".
           DISPLAY SY-CH SY-CH2 SY-CH3.
           STOP RUN.
