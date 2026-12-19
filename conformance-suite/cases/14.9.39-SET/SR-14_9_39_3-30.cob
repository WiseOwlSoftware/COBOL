      *>--- conformance-case
      *> id: SR-14_9_39_3-30
      *> rules: [SR-14.9.39.3-30]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR30 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Format 14 sets the capacity data item
      *> itself: "Data-name-2 shall reference a data item defined in the
      *> CAPACITY phrase of a dynamic-capacity-table format OCCURS
      *> clause" (§2023:14.9.39.3 SR29), so SET WS-CAP TO n, not SET
      *> TAB-ENTRY CAPACITY TO n.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TABLE.
           05  TAB-ENTRY PIC X(3)
               OCCURS DYNAMIC CAPACITY IN WS-CAP
               FROM 2 TO 10 INITIALIZED.
       01  WS-OUT PIC 99.
       01  WS-OUT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE WS-CAP TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           SET WS-CAP TO 5
           MOVE WS-CAP TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           SET WS-CAP TO 2
           MOVE WS-CAP TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           STOP RUN.
