      *>--- conformance-case
      *> id: SR-13_18_32_3-4
      *> rules: [SR-13.18.32.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.32.3 SR4 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.32.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: JUSTIFIED and DYNAMIC LENGTH on separate
      *> items is the legal form. Without LIMIT the dynamic item's
      *> maximum is implementor-defined (13.18.19.4 GR2); add LIMIT.
      *> (§2023:13.18.32.4 GR2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-J       PIC X(5) JUSTIFIED RIGHT.
       01  WS-D       PIC X DYNAMIC LENGTH LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WS-J.
           DISPLAY "[" WS-J "]".
           MOVE "AB" TO WS-D.
           DISPLAY "[" WS-D "]".
           STOP RUN.
