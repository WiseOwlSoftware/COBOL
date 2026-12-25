      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_2-2
      *> rules: [1985-GR-VI.6.3.1.2-2, 1985-GR-III.2-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2 GR2 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> W-UPPER holds uppercase letters and spaces alone, W-LOWER
      *> lowercase ones, each with both ends of the alphabet.
      *> W-BRACKET holds a left bracket, no letter; its code lies between
      *> those of Z and a in ASCII. Fails if one range of codes, from A
      *> to z, is taken for the letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-MIXED  PIC X(10) VALUE "Ab Cd eF".
       01  W-DIGIT  PIC X(10) VALUE "Ab1".
       01  W-UPPER  PIC X(10) VALUE "AMZ".
       01  W-LOWER  PIC X(10) VALUE "amz".
       01  W-BRACKET PIC X(3) VALUE "A[z".
       PROCEDURE DIVISION.
       P1.
           IF W-MIXED IS ALPHABETIC
               DISPLAY "MIXED ALPHABETIC"
           ELSE
               DISPLAY "MIXED NOT ALPHABETIC".
           IF W-DIGIT IS ALPHABETIC
               DISPLAY "DIGIT ALPHABETIC"
           ELSE
               DISPLAY "DIGIT NOT ALPHABETIC".
           IF W-UPPER IS ALPHABETIC
               DISPLAY "UPPER ALPHABETIC"
           ELSE
               DISPLAY "UPPER NOT ALPHABETIC".
           IF W-LOWER IS ALPHABETIC
               DISPLAY "LOWER ALPHABETIC"
           ELSE
               DISPLAY "LOWER NOT ALPHABETIC".
           IF W-BRACKET IS ALPHABETIC
               DISPLAY "BRACKET ALPHABETIC"
           ELSE
               DISPLAY "BRACKET NOT ALPHABETIC".
           STOP RUN.
