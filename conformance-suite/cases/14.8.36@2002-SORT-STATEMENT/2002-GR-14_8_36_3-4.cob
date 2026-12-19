      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-4
      *> rules: [2002-GR-14.8.36.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR4 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: If the DUPLICATES phrase is not specified and the
      *> contents of all the key data items ... are equal ... the
      *> relative order of the contents of these table elements is
      *> undefined; what the text leaves to the implementor, which this
      *> test does not show: GR4: 'the relative order of the contents of
      *> these table elements is undefined' leaves open whether 3A or 3C
      *> comes first. The test also DISPLAYs unedited numeric K, whose
      *> device form 14.9.11.4 GR1 leaves to the implementor (undefined:
      *> §2002:B.2 item 55); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "3A1B3C2D".
          05 E OCCURS 4 TIMES.
             10 K PIC 9.
             10 D PIC X.
       PROCEDURE DIVISION.
           SORT E ON ASCENDING KEY K
           DISPLAY D (1)
           DISPLAY D (2)
           IF K (1) = 1 AND K (2) = 2 AND K (3) = 3 AND K (4) = 3
              DISPLAY "KEYS OK"
           ELSE
              DISPLAY "KEYS BAD"
           END-IF
           IF (D (3) = "A" AND D (4) = "C")
              OR (D (3) = "C" AND D (4) = "A")
              DISPLAY "PAIR OK"
           ELSE
              DISPLAY "PAIR BAD"
           END-IF
           STOP RUN.
