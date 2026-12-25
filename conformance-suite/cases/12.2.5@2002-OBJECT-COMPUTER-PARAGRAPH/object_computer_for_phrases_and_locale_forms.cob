      *>--- conformance-case
      *> id: object_computer_for_phrases_and_locale_forms
      *> rules: [2002-FMT-12.2.5.1, 2002-GR-12.2.5.3-9,
      *>    2002-SR-12.2.5.2-1, 2002-SR-12.2.5.2-2, 2014-FMT-12.3.5.1,
      *>    FMT-12.3.6.2, GR-12.3.6.4-9]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.1: the forms of the paragraph that need no
      *> name of the implementor. The computer-name is left out;
      *> each clause is written with both FOR phrases in either
      *> order and with two phrases or alphabets by position, the
      *> sequence with one FOR phrase too; the clauses come in
      *> either order; LOCALE, SYSTEM-DEFAULT and USER-DEFAULT
      *> stand in either place. The sequences show which alphabet
      *> each phrase names (§2002:12.2.5.3 GR9). Under AREV and
      *> NREV the order is C, B, A: B is before A.
      *> OBJFOR: both by FOR. OBJREV: both by FOR, the national one
      *> first. OBJNAT: FOR NATIONAL alone. OBJPOS: AREV and NREV
      *> by position. In each, B before A in the sequences it
      *> names.
      *> No class condition is evaluated: the classification clause
      *> is shown by its acceptance, and with one FOR phrase in
      *> classification_for_national_leaves_alphanumeric and
      *> classification_for_alphanumeric_leaves_national. Fails if
      *> a form is refused, or if a FOR phrase names the sequence
      *> of the other class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJFOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS AREV
               FOR NATIONAL IS NREV
           CHARACTER CLASSIFICATION
               FOR ALPHANUMERIC IS LOCALE
               FOR NATIONAL IS USER-DEFAULT.
       SPECIAL-NAMES.
           ALPHABET AREV IS "C" "B" "A"
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-A PIC X VALUE "A".
       01  N-A PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-A > "B"
               DISPLAY "BOTH, ALPHANUMERIC"
           ELSE
               DISPLAY "WRONG: BOTH, ALPHANUMERIC"
           END-IF
           IF N-A > N"B"
               DISPLAY "BOTH, NATIONAL"
           ELSE
               DISPLAY "WRONG: BOTH, NATIONAL"
           END-IF
           CALL "OBJREV"
           CALL "OBJNAT"
           CALL "OBJPOS"
           STOP RUN.
       END PROGRAM OBJFOR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJREV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CLASSIFICATION
               FOR NATIONAL LOCALE
               FOR ALPHANUMERIC SYSTEM-DEFAULT
           SEQUENCE
               FOR NATIONAL NREV
               FOR ALPHANUMERIC AREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS "C" "B" "A"
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-A PIC X VALUE "A".
       01  N-A PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-A > "B"
               DISPLAY "REVERSED, ALPHANUMERIC"
           ELSE
               DISPLAY "WRONG: REVERSED, ALPHANUMERIC"
           END-IF
           IF N-A > N"B"
               DISPLAY "REVERSED, NATIONAL"
           ELSE
               DISPLAY "WRONG: REVERSED, NATIONAL"
           END-IF
           GOBACK.
       END PROGRAM OBJREV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NREV
           CHARACTER CLASSIFICATION IS USER-DEFAULT SYSTEM-DEFAULT.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-A PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N-A > N"B"
               DISPLAY "NATIONAL ALONE"
           ELSE
               DISPLAY "WRONG: NATIONAL ALONE"
           END-IF
           GOBACK.
       END PROGRAM OBJNAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LOCALE USER-DEFAULT
           PROGRAM COLLATING SEQUENCE IS AREV NREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS "C" "B" "A"
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-A PIC X VALUE "A".
       01  N-A PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-A > "B"
               DISPLAY "BY POSITION, ALPHANUMERIC"
           ELSE
               DISPLAY "WRONG: BY POSITION, ALPHANUMERIC"
           END-IF
           IF N-A > N"B"
               DISPLAY "BY POSITION, NATIONAL"
           ELSE
               DISPLAY "WRONG: BY POSITION, NATIONAL"
           END-IF
           GOBACK.
       END PROGRAM OBJPOS.
