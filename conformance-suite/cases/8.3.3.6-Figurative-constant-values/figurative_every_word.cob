      *>--- conformance-case
      *> id: figurative_every_word
      *> rules: [FMT-8.3.3.6.2, GR-8.3.3.6.4-2,
      *>    2002-FMT-8.3.1.2.5.1, 2014-FMT-8.3.1.2.5.1, GR-8.3.3.1-p1,
      *>    2014-GR-8.3.1.2.5.3-2, 2002-GR-8.3.1.2.5.3-2,
      *>    2002-GR-8.3.1.2-p1, 2014-GR-8.3.1.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.2 (§2014:8.3.1.2.5.1, §2002:8.3.1.2.5.1),
      *> formats 1 to 7: every spelling, with ALL and without it. A
      *> figurative constant associated with a fixed-length item fills
      *> it (GR2). H and L print the number of each spelling that
      *> filled its item. The program collating sequence is that of
      *> ISO/IEC 646, where z and the space have characters after and
      *> before them, and the symbolic character is the 43rd of it, *.
      *> Fails if a spelling is refused, is another character, or
      *> does not fill the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGWORDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           SYMBOLIC CHARACTERS STAR IS 43 IN ISO-SEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 6.
       01 I PIC 9.
       01 I-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO E (1).
           MOVE ZEROS TO E (2).
           MOVE ZEROES TO E (3).
           MOVE ALL ZERO TO E (4).
           MOVE ALL ZEROS TO E (5).
           MOVE ALL ZEROES TO E (6).
           DISPLAY "Z=" T.
           MOVE ALL "-" TO T.
           MOVE SPACE TO E (1).
           MOVE SPACES TO E (2).
           MOVE ALL SPACE TO E (4).
           MOVE ALL SPACES TO E (5).
           DISPLAY "S=" T.
           MOVE QUOTE TO E (1).
           MOVE QUOTES TO E (2).
           MOVE ALL QUOTE TO E (3).
           MOVE ALL QUOTES TO E (4).
           MOVE STAR TO E (5).
           MOVE ALL STAR TO E (6).
           DISPLAY "Q=" T.
           MOVE HIGH-VALUE TO E (1).
           MOVE HIGH-VALUES TO E (2).
           MOVE ALL HIGH-VALUE TO E (3).
           MOVE ALL HIGH-VALUES TO E (4).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               IF E (I) (1:1) > "z" AND E (I) (3:1) = E (1) (1:1)
                   MOVE I TO I-E
                   DISPLAY "H" I-E
               END-IF
           END-PERFORM.
           MOVE LOW-VALUE TO E (1).
           MOVE LOW-VALUES TO E (2).
           MOVE ALL LOW-VALUE TO E (3).
           MOVE ALL LOW-VALUES TO E (4).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               IF E (I) (1:1) < SPACE AND E (I) (3:1) = E (1) (1:1)
                   MOVE I TO I-E
                   DISPLAY "L" I-E
               END-IF
           END-PERFORM.
           MOVE ALL "AB" TO E (1).
           DISPLAY "A=" E (1).
           STOP RUN.
