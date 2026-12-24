      *>--- conformance-case
      *> id: classification_for_national_leaves_alphanumeric
      *> rules: [2002-GR-12.2.5.3-5]
      *> accept: [2002]
      *> requires: [A.3-15, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR5e: "If locale-phrase-1 is not specified,
      *> the initial alphanumeric character classification is the
      *> character classification associated with the computer's
      *> coded character set". The clause here has the phrase FOR
      *> NATIONAL alone, so no locale is in effect for the
      *> classification of alphanumeric data, and §2002:8.8.4.1.3.3
      *> GR2b, c and d count the basic letters and the space and
      *> nothing else.
      *> Of all the characters of the alphanumeric set, from the
      *> first to the highest, which is HIGH-VALUE, 53 are
      *> alphabetic (52 letters and the space), 27 alphabetic-upper
      *> and 27 alphabetic-lower, in every character set.
      *> Fails where the locale of the national phrase classifies
      *> alphanumeric data too and has other letters.
      *> The mark: the check refuses every CHAR and ORD that reads a
      *> native position. The three counts do not depend on them, but
      *> the check cannot see that.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X.
       01  I PIC 9(9) BINARY.
       01  HIGHEST PIC 9(9) BINARY.
       01  N-A PIC 9(5) VALUE 0.
       01  N-U PIC 9(5) VALUE 0.
       01  N-L PIC 9(5) VALUE 0.
       01  E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE HIGHEST = FUNCTION ORD (HIGH-VALUE)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > HIGHEST
               MOVE FUNCTION CHAR (I) TO C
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
