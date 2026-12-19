      *>--- conformance-case
      *> id: SR-14_9_39_3-28
      *> rules: [SR-14.9.39.3-28]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR28 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.39.4 GR26) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Identifier-11 belongs to Format 12
      *> (save-locale), which the program never uses; add a save-locale
      *> SET (and restore) so the governed form is exercised. Output
      *> unchanged. (§2023:14.9.39.4 GR26)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4) VALUE "ABCD".
       01 W-P1 USAGE POINTER.
       01 W-P2 USAGE POINTER.
       PROCEDURE DIVISION.
           SET W-P1 TO NULL
           IF W-P1 = NULL
               DISPLAY "NULL OK"
           ELSE
               DISPLAY "NULL BAD"
           END-IF
           SET W-P2 TO ADDRESS OF W-X
           IF W-P2 NOT = NULL
               DISPLAY "ADDR OK"
           ELSE
               DISPLAY "ADDR BAD"
           END-IF
           SET W-P1 TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO W-P1
           SET W-P1 TO W-P2
           IF W-P1 = W-P2
               DISPLAY "EQUAL OK"
           ELSE
               DISPLAY "EQUAL BAD"
           END-IF
           STOP RUN.
