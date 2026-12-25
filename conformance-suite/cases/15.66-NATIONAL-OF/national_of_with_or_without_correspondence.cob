      *>--- conformance-case
      *> id: national_of_with_or_without_correspondence
      *> rules: [RV-15.66.4-2,
      *>    RV-15.66.4-3,
      *>    2002-RV-15.53.3-2,
      *>    2002-RV-15.53.3-3,
      *>    2014-RV-15.61.3-2,
      *>    2014-RV-15.61.3-3,
      *>    2002-RV-15.5-T22.48]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.61.3 RV2: "If argument-2 is specified, each character
      *> in argument-1 that has no corresponding national
      *> representation is converted to the substitution character
      *> specified by argument-2." RV3: with argument-2 omitted such a
      *> character gives an implementor-defined substitution character
      *> "and the EC-DATA-CONVERSION exception condition is set to
      *> exist".
      *>
      *> Which characters have a correspondence is the implementor's
      *> (RV1), so the program asks the implementation and then holds
      *> it to its answer, as display_of_with_or_without_correspondence
      *> does. The characters are LOW-VALUE and HIGH-VALUE, the two
      *> ends of the program collating sequence. If the reference
      *> without argument-2 sets EC-DATA-CONVERSION, the character has
      *> none, and the references with N"*" and N"#" return those. If
      *> it sets nothing, all three return the same.
      *>
      *> "Each character" that has none is converted: A, the
      *> character, B and the character again are converted together,
      *> and the result is that of the four parts in this order, with
      *> N"*" for each of the two where the character has no
      *> correspondence. A compiler that replaces the first one only,
      *> or the whole value by one character, shows another result.
      *> MX holds the character twice, each time after a letter: "each
      *> character" without a correspondence is replaced, and A and B
      *> are kept.
       >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AC PIC X.
       01  AM.
           05  FILLER PIC X VALUE "A".
           05  AM-1 PIC X.
           05  FILLER PIC X VALUE "B".
           05  AM-2 PIC X.
       01  R0 PIC N(4).
       01  R1 PIC N(4).
       01  R2 PIC N(4).
       01  RM PIC N(16).
       01  XM PIC N(16).
       01  E0 PIC X(31).
       01  E1 PIC X(31).
       01  R3 PIC N(4).
       01  MX.
           05  MA PIC X VALUE "A".
           05  M1 PIC X.
           05  MB PIC X VALUE "B".
           05  M2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO AC.
           PERFORM CONVERT-IT.
           MOVE HIGH-VALUE TO AC.
           PERFORM CONVERT-IT.
           STOP RUN.
       CONVERT-IT.
           SET LAST EXCEPTION TO OFF.
           MOVE FUNCTION NATIONAL-OF (AC) TO R0.
           MOVE FUNCTION EXCEPTION-STATUS TO E0.
           SET LAST EXCEPTION TO OFF.
           MOVE FUNCTION NATIONAL-OF (AC N"*") TO R1.
           MOVE FUNCTION NATIONAL-OF (AC N"#") TO R2.
           MOVE FUNCTION EXCEPTION-STATUS TO E1.
           MOVE AC TO AM-1.
           MOVE AC TO AM-2.
           MOVE FUNCTION NATIONAL-OF (AM N"*") TO RM.
           MOVE SPACES TO XM.
           IF E1 = SPACES
               DISPLAY "ARGUMENT-2 SETS NO CONDITION"
           ELSE
               DISPLAY "ARGUMENT-2 SETS A CONDITION".
           IF E0 = "EC-DATA-CONVERSION"
               PERFORM NO-CORRESPONDENCE
           ELSE
               PERFORM CORRESPONDENCE.
           MOVE AC TO M1.
           MOVE AC TO M2.
           MOVE FUNCTION NATIONAL-OF (MX N"#") TO R3.
           IF R3 (1:1) = N"A" AND R3 (3:1) = N"B"
                   AND R3 (2:1) = R2 (1:1) AND R3 (4:1) = R2 (1:1)
               DISPLAY "EACH CHARACTER OK"
           ELSE
               DISPLAY "EACH CHARACTER WRONG".
       NO-CORRESPONDENCE.
           IF R1 = N"*" AND R2 = N"#"
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "SUBSTITUTION CHARACTER NOT RETURNED".
           STRING FUNCTION NATIONAL-OF ("A") N"*"
               FUNCTION NATIONAL-OF ("B") N"*"
               DELIMITED BY SIZE INTO XM.
           PERFORM SHOW-FOUR.
       CORRESPONDENCE.
           IF E0 = SPACES AND R1 = R0 AND R2 = R0
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "SUBSTITUTION WITHOUT CONDITION".
           STRING FUNCTION NATIONAL-OF ("A") FUNCTION NATIONAL-OF (AC)
               FUNCTION NATIONAL-OF ("B") FUNCTION NATIONAL-OF (AC)
               DELIMITED BY SIZE INTO XM.
           PERFORM SHOW-FOUR.
       SHOW-FOUR.
           IF RM = XM
               DISPLAY "FOUR CHARACTERS OK"
           ELSE
               DISPLAY "FOUR CHARACTERS WRONG".
