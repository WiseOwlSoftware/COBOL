      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XVI_2_3_2
      *> rules: [1985-FMT-XVI.2.3.2]
      *> accept: [85]
      *>---
      *> §1985:XVI.2.3.2 (THE SEGMENT-LIMIT CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XCOMP.
       OBJECT-COMPUTER. XCOMP
           SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION 0.
       P1.
           DISPLAY "FIXED".
           PERFORM OVL-SECT.
           EXIT PROGRAM.
       OVL-SECT SECTION 20.
       P2.
           DISPLAY "OVERLAY".
       END PROGRAM SEGLIM.
      *>--- test
      *> id: pb5379-segment-limit-three-digits
      *> rules: [1985-FMT-XVI.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5379 - §1985:III.2: "A segment-number may be
      *>   expressed either as a one or two digit number". SEGMENT-LIMIT
      *>   IS 010 is three digits though its value is 10. Expected:
      *>   COBOL6819 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5379NL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 010.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
