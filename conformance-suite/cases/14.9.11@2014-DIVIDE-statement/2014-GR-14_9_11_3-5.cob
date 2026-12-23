      *>--- conformance-case
      *> id: 2014-GR-14_9_11_3-5
      *> rules: [2014-GR-14.9.11.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.11.3 GR5 (DIVIDE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLIASING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 17.
       01 C PIC 99.
       01 R PIC 99.
       01 AE PIC Z9.
       01 BE PIC Z9.
       01 CE PIC Z9.
       01 RE PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B GIVING B C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           MOVE 17 TO B
           DIVIDE B BY A GIVING A C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           MOVE 3 TO A
           DIVIDE B BY A GIVING B C
           MOVE A TO AE
           MOVE B TO BE
           MOVE C TO CE
           DISPLAY AE "," BE "," CE
           STOP RUN.
