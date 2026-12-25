      *>--- conformance-case
      *> id: w85_1985-FMT-VI_6_17_2
      *> rules: [1985-FMT-VI.6.17.2, 1985-GR-VI.6.17.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> 1985-FMT-VI.6.17.2 (THE INITIALIZE STATEMENT, general
      *>   format): INITIALIZE identifier-1 with no REPLACING
      *>   phrase, and with a REPLACING phrase of the four
      *>   categories ALPHABETIC, ALPHANUMERIC, NUMERIC and
      *>   NUMERIC-EDITED DATA BY identifier-2 or literal-1;
      *>   each is an accepted form.
      *> Derivation. Line 1: "When the statement is written
      *>   without the REPLACING phrase, data items of the
      *>   categories alphabetic, alphanumeric, and
      *>   alphanumeric edited are set to spaces; data items
      *>   of the categories numeric and numeric edited are
      *>   set to zeros." (§1985:VI.6.17.4 GR5), so AL and AN
      *>   are three spaces, NU is 000 and NE, a numeric
      *>   edited item of picture Z9.9, shows the zero value
      *>   as " 0.0"; the elementary FILLER is untouched
      *>   ("Index data items and elementary FILLER data items
      *>   are not affected by the execution of an INITIALIZE
      *>   statement." §1985:VI.6.17.4 GR3), so the group REC
      *>   displays as six spaces, 000, " 0.0" and F.
      *> Line 2: with the REPLACING phrase "The data item
      *>   referenced by identifier-2 or literal-1 acts as the
      *>   sending operand in an implicit MOVE statement to
      *>   the identified item." (§1985:VI.6.17.4 GR2), so Q
      *>   moves to the alphabetic AL (Q and two spaces), the
      *>   value of SRC (Q) to AN, 7 to NU (007) and 3 to NE
      *>   (" 3.0"); FILLER stays F. Line 3: only "any
      *>   elementary item within the data item referenced by
      *>   identifier-1 is initialized only if it belongs to
      *>   the category specified in the REPLACING phrase"
      *>   (§1985:VI.6.17.4 GR2a), so only NU changes, to 005.
      *> How it can fail: a compiler that rejects a form,
      *>   initializes FILLER, or initializes an item of a
      *>   category the phrase does not name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85INIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  AL     PIC A(3).
           05  AN     PIC X(3).
           05  NU     PIC 9(3).
           05  NE     PIC Z9.9.
           05  FILLER PIC X VALUE "F".
       01  SRC    PIC X VALUE "Q".
       01  NUM    PIC 9 VALUE 7.
       01  E-NU   PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SET-REC.
           INITIALIZE REC.
           PERFORM SHOW.
           DISPLAY "1 G=" REC.
           PERFORM SET-REC.
           INITIALIZE REC
               REPLACING ALPHABETIC DATA BY "Q"
                         ALPHANUMERIC DATA BY SRC
                         NUMERIC DATA BY NUM
                         NUMERIC-EDITED DATA BY 3.
           PERFORM SHOW.
           DISPLAY "2 G=" REC.
           PERFORM SET-REC.
           INITIALIZE REC REPLACING NUMERIC DATA BY 5.
           PERFORM SHOW.
           STOP RUN.
       SET-REC.
           MOVE "ABC" TO AL.
           MOVE "XYZ" TO AN.
           MOVE 123 TO NU.
           MOVE 12.5 TO NE.
       SHOW.
           MOVE NU TO E-NU.
           DISPLAY "A=" AL "|" AN "|" E-NU "|" NE "|".
