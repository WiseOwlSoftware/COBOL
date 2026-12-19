      *>--- conformance-case
      *> id: FMT-13_18_33_2
      *> rules: [FMT-13.18.33.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.2 (Level-number). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.33.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A PIC X(3) VALUE "ABC".
          05 B PIC 9(2) VALUE 42.
       77 C PIC X VALUE "Z".
       PROCEDURE DIVISION.
           DISPLAY GRP
           DISPLAY C
           STOP RUN.
