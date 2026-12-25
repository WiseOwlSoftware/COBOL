      *>--- conformance-case
      *> id: 1985-GR-VI_6_27_4-18
      *> rules: [1985-GR-VI.6.27.4-18, 1985-GR-VI.6.27.4-19,
      *>    1985-GR-VI.6.27.4-20, 2002-GR-14.8.44.3-17,
      *>    2014-GR-14.9.44.3-17]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.4 GR18 (THE UNSTRING STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR18 and GR20: "If a procedure branching or conditional
      *> statement which causes explicit transfer of control is
      *> executed, control is transferred in accordance with the rules
      *> for that statement": the GO TO of ON OVERFLOW (P1) and that of
      *> NOT ON OVERFLOW (P2) skip the statement after END-UNSTRING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(7) VALUE "AB,CD,E".
       01  F1  PIC X(2).
       01  F2  PIC X(2).
       01  F3  PIC X(2).
       PROCEDURE DIVISION.
       P1.
           UNSTRING SRC DELIMITED BY "," INTO F1 F2
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-UNSTRING
           DISPLAY "F1=" F1 " F2=" F2
           DISPLAY "END"
           UNSTRING SRC DELIMITED BY "," INTO F1 F2
               ON OVERFLOW DISPLAY "JUMP 1" GO TO P2
           END-UNSTRING
           DISPLAY "NOT REACHED 1".
       P2.
           UNSTRING SRC DELIMITED BY "," INTO F1 F2 F3
               ON OVERFLOW DISPLAY "WRONG"
               NOT ON OVERFLOW DISPLAY "JUMP 2" GO TO P3
           END-UNSTRING
           DISPLAY "NOT REACHED 2".
       P3.
           DISPLAY "F3=" F3
           STOP RUN.
