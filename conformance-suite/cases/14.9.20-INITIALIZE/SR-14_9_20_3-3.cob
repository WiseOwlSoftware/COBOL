      *>--- conformance-case
      *> id: SR-14_9_20_3-3
      *> rules: [SR-14.9.20.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.20.3 SR3 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: a USAGE POINTER item is "at level 1 or ...
      *> subordinate to a type declaration that includes the STRONG
      *> phrase" (§2023:13.18.60.3 SR14): the pointer INITIALIZE
      *> replaces is a level-1 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TARGET-ITEM PIC X(4) VALUE "ABCD".
       01 SRC-PTR USAGE POINTER.
       01 G-PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET SRC-PTR TO ADDRESS OF TARGET-ITEM
           SET G-PTR TO NULL
           INITIALIZE G-PTR REPLACING DATA-POINTER DATA BY SRC-PTR
           IF G-PTR = SRC-PTR
              DISPLAY "PTR REPLACED"
           ELSE
              DISPLAY "PTR NOT REPLACED"
           END-IF
           IF G-PTR = NULL
              DISPLAY "PTR NULL"
           ELSE
              DISPLAY "PTR NOT NULL"
           END-IF
           STOP RUN.
