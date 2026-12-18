      *>--- conformance-case
      *> id: 2002-GR-11_8_4_2-1
      *> rules: [2002-GR-11.8.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR1 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since native arithmetic techniques are
      *> implementor-defined, what observable result, if any, must
      *> differ under ARITHMETIC IS NATIVE versus STANDARD? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHN.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 30.
       01 C PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           ADD A B GIVING C
           DISPLAY C
           COMPUTE C = A * 3 + 4
           DISPLAY C
           SUBTRACT A FROM B GIVING C
           DISPLAY C
           STOP RUN.
