      *>--- conformance-case
      *> id: AR-15_59_3-3
      *> rules: [AR-15.59.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.59.3 AR3 (MAX function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:15.59.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: The comparison uses the program collating
      *> sequence, which defaults to the implementor-defined native
      *> sequence (3.129); pin it to STANDARD-1 so XYZ and D are
      *> portable. (§2023:15.59.4 RV1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX("ABC" "XYZ" "MNO")
           DISPLAY FUNCTION MAX("B" "D" "A")
           STOP RUN.
