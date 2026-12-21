      *>--- conformance-case
      *> id: FMT-14_9_15_2
      *> rules: [FMT-14.9.15.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.15.2 (FREE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.15.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR-1 USAGE POINTER.
       01 PTR-2 USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE 10 CHARACTERS RETURNING PTR-1
           ALLOCATE 20 CHARACTERS RETURNING PTR-2
           FREE PTR-1 PTR-2
           DISPLAY "FREED"
           STOP RUN.
