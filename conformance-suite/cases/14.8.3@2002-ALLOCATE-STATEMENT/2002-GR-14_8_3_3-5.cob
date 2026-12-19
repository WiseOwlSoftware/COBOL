      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-5
      *> rules: [2002-GR-14.8.3.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR5 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: if storage is not available, data-name-2 is
      *> set to NULL; GR4: if it is available, data-name-2 is set to the
      *> address of that storage; what the text leaves to the
      *> implementor, which this test does not show: "If the specified
      *> amount of storage is not available for allocation" — the 2002
      *> text never says how much storage is available. Whether
      *> 999999999999999999 bytes can be obtained is left to the
      *> processor, so NULL vs an address is open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET PTR TO ADDRESS OF W
           ALLOCATE 999999999999999999 CHARACTERS RETURNING PTR
           IF PTR = ADDRESS OF W
              DISPLAY "UNCHANGED"
           ELSE
              DISPLAY "SET"
           END-IF
           STOP RUN.
