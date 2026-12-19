      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_1
      *> rules: [2002-GR-C.2.1-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 1 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: C.2.1
      *> Latin row lists 0041-005A, 0061-007A (basic letters) with
      *> 00C0-00D6 etc.; whether ä/Ä may appear in a user-defined word
      *> depends on the implementation's extended letters; what the text
      *> leaves to the implementor, which this test does not show: The
      *> 2002 text leaves the set of extended letters and the computer's
      *> coded character set to the implementor; Annex C only recommends
      *> this repertoire. So ä/Ä in user-defined words need not be
      *> accepted. DISPLAY of unedited zähler is also non-portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. latin1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 zaehler PIC 9(3) VALUE 7.
       01 zaehler-ed PIC Z99.
       01 Aerger PIC X(5) VALUE "latin".
       PROCEDURE DIVISION.
           ADD 5 TO ZAEHLER
           MOVE zaehler TO zaehler-ed
           DISPLAY zaehler-ed
           DISPLAY aERGER
           STOP RUN.
