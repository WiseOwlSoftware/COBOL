      *>--- conformance-case
      *> id: pb9103_high_low_value_locale_sequence
      *> rules: [2014-GR-8.3.1.2.5.3-5, 2014-GR-8.3.1.2.5.3-6,
      *>    GR-8.3.3.6.4-6, GR-8.3.3.6.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9103. "When locale category LC_COLLATE is in
      *> effect for the program collating sequence, HIGH-VALUES is
      *> the character, or multiple-character combination, that has
      *> the highest ordinal position in the collating sequence
      *> specified by the locale in effect" (§2014:8.3.1.2.5.3 GR5),
      *> LOW-VALUES the lowest (GR6), and a national context takes
      *> the national sequence.
      *> OUTSIDE counts the characters of the first 256 positions of
      *> each sequence that compare above HIGH-VALUE or below
      *> LOW-VALUE: none may. TOP: the last letters stay below
      *> HIGH-VALUES. BOTTOM: the space stays above LOW-VALUES. ORD
      *> LOW is 1, the lowest ordinal position (§2014:15.65.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9103D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ESA ESN.
       SPECIAL-NAMES.
           ALPHABET ESA IS LOCALE ES
           ALPHABET ESN FOR NATIONAL IS LOCALE ES
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  H PIC X.
       01  L PIC X.
       01  HN PIC N.
       01  LN PIC N.
       01  C PIC X.
       01  CN PIC N.
       01  I PIC 9(3).
       01  BAD PIC 9(3) VALUE 0.
       01  BADN PIC 9(3) VALUE 0.
       01  O PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUES TO H HN
           MOVE LOW-VALUES TO L LN
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 256
              MOVE FUNCTION CHAR(I) TO C
              IF C > HIGH-VALUE OR C < LOW-VALUE OR C > H OR C < L
                 ADD 1 TO BAD
              END-IF
              MOVE FUNCTION CHAR-NATIONAL(I) TO CN
              IF CN > HIGH-VALUE OR CN < LOW-VALUE
                    OR CN > HN OR CN < LN
                 ADD 1 TO BADN
              END-IF
           END-PERFORM
           DISPLAY "OUTSIDE " BAD " " BADN
           MOVE "z" TO C
           MOVE N"Z" TO CN
           IF C < H AND CN < HN DISPLAY "TOP" ELSE DISPLAY "NOT".
           MOVE SPACE TO C CN
           IF C > L AND CN > LN DISPLAY "BOTTOM" ELSE DISPLAY "NOT".
           MOVE FUNCTION ORD(L) TO O
           DISPLAY "ORD LOW " O
           STOP RUN.
