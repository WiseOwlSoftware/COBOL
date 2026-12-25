      *>--- conformance-case
      *> id: 1985-GR-XVI_2_3_4-1
      *> rules: [1985-GR-XVI.2.3.4-2]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002, segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.3.4 GR2 (THE SEGMENT-LIMIT CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "Those segments having segment-numbers from the segment-limit
      *> through 49 are considered as overlayable fixed segments":
      *> OVL-SEC is the last of them, 49, and keeps the altered GO TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 00.
       M1.
           PERFORM OVL-SEC.
           ALTER SW TO PROCEED TO B-PARA.
           PERFORM OVL-SEC.
           STOP RUN.
       OVL-SEC SECTION 49.
       SW.
           GO TO A-PARA.
       A-PARA.
           DISPLAY "A".
           GO TO OVL-EXIT.
       B-PARA.
           DISPLAY "B".
       OVL-EXIT.
           EXIT.
