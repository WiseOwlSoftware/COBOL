      *>--- conformance-case
      *> id: classification_for_alphanumeric_leaves_national
      *> rules: [2002-GR-12.2.5.3-5, GR-12.3.6.4-5, 2014-GR-12.3.5.3-5,
      *>    FMT-12.3.6.2,
      *>    2014-FMT-12.3.5.1,
      *>    2002-FMT-12.2.5.1]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.3 GR5j: "If locale-phrase-2 is not specified,
      *> the initial national character classification is the
      *> character classification associated with the computer's
      *> coded character set in effect for national characters at
      *> runtime". So the FOR ALPHANUMERIC phrase leaves the
      *> classification of national data, and §2002:8.8.4.1.3.3
      *> GR2b, c and d count the basic letters and the space and
      *> nothing else.
      *> Of all the characters of the national set, from the first
      *> to the highest, which is HIGH-VALUE, 53 are alphabetic (52
      *> letters and the space), 27 alphabetic-upper and 27
      *> alphabetic-lower, in every character set.
      *> Fails where the locale of the alphanumeric phrase
      *> classifies national data too and has other letters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSALN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC N.
       01  I PIC 9(9) BINARY.
       01  HIGHEST PIC 9(9) BINARY.
       01  N-A PIC 9(5) VALUE 0.
       01  N-U PIC 9(5) VALUE 0.
       01  N-L PIC 9(5) VALUE 0.
       01  E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO C
           COMPUTE HIGHEST = FUNCTION ORD (C)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > HIGHEST
               MOVE FUNCTION CHAR-NATIONAL (I) TO C
               IF C IS ALPHABETIC
                   ADD 1 TO N-A
               END-IF
               IF C IS ALPHABETIC-UPPER
                   ADD 1 TO N-U
               END-IF
               IF C IS ALPHABETIC-LOWER
                   ADD 1 TO N-L
               END-IF
           END-PERFORM
           MOVE N-A TO E
           DISPLAY "ALPHABETIC " E
           MOVE N-U TO E
           DISPLAY "UPPER " E
           MOVE N-L TO E
           DISPLAY "LOWER " E
           STOP RUN.
