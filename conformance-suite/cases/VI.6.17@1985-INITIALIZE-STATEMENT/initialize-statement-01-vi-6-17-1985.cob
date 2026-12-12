      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_17_2
      *> rules: [1985-FMT-VI.6.17.2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.17.2 (THE INITIALIZE STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-N PIC 9(3) VALUE 123.
           05  WS-A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           INITIALIZE WS-GRP REPLACING NUMERIC DATA 5.
           DISPLAY WS-N.
           STOP RUN.
      *>--- test
      *> id: pb5180-initialize-replacing-two-categories-85
      *> rules: [1985-FMT-VI.6.17.2]
      *>---
      *> §1985:VI.6.17.2 (THE INITIALIZE STATEMENT) prints the five
      *> category words of a REPLACING item in plain braces with no
      *> choice indicators, and §1985:IV.2.1.4: "When braces, { } ,
      *> enclose a portion of a general format, one of the options
      *> contained within the braces must be either explicitly
      *> specified or implicitly selected." So the REPLACING item below,
      *> NUMERIC ALPHANUMERIC DATA BY ZERO, names one category too many
      *> at 85; the 1985 spelling of the request is two items. A
      *> refusal at 85: a compiler that accepts it fails (kb/Work
      *> PB5180).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5180IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3) VALUE 123.
           05  X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           INITIALIZE G REPLACING NUMERIC ALPHANUMERIC DATA BY ZERO.
           DISPLAY G.
           STOP RUN.
      *>--- test
      *> id: w85_1985-FMT-VI_6_17_2
      *> rules: [1985-FMT-VI.6.17.2]
      *> accept: [85]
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
           EXIT PROGRAM.
       SET-REC.
           MOVE "ABC" TO AL.
           MOVE "XYZ" TO AN.
           MOVE 123 TO NU.
           MOVE 12.5 TO NE.
       SHOW.
           MOVE NU TO E-NU.
           DISPLAY "A=" AL "|" AN "|" E-NU "|" NE "|".
       END PROGRAM W85INIT.
      *>--- test
      *> id: pb5813_initialize_refmod_alphabetic
      *> rules: [1985-GR-VI.6.17.4-1, 1985-GR-VI.6.17.4-2, GR-14.9.20.4-2, GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6, SR-14.9.20.3-8]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.4.4 GR5 keeps the category of a reference-
      *> modified item "except that the categories numeric, numeric
      *> edited, and alphanumeric edited are considered class and
      *> category alphanumeric"; alphabetic is not named, so a slice
      *> of a PIC A item is still alphabetic. §1985:VI.6.17.4 GR2
      *> initializes an item "only if it belongs to the category
      *> specified in the REPLACING phrase". (cite.py --check OK for
      *> both.) Legs: INITIALIZE WA (2:1) REPLACING ALPHABETIC writes
      *> Q (M1); the same on WB with ALPHANUMERIC changes nothing
      *> (M2); a slice of a PIC X item is alphanumeric, so REPLACING
      *> ALPHANUMERIC writes (M3) and REPLACING ALPHABETIC does not
      *> (M4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5813A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WA PIC A(3) VALUE "abc".
       01  WB PIC A(3) VALUE "abc".
       01  WC PIC X(3) VALUE "abc".
       01  WD PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       P0.
           INITIALIZE WA (2:1) REPLACING ALPHABETIC DATA BY "Q".
           DISPLAY "M1[" WA "]".
           INITIALIZE WB (2:1) REPLACING ALPHANUMERIC DATA BY "Q".
           DISPLAY "M2[" WB "]".
           INITIALIZE WC (2:1) REPLACING ALPHANUMERIC DATA BY "Q".
           DISPLAY "M3[" WC "]".
           INITIALIZE WD (2:1) REPLACING ALPHABETIC DATA BY "Q".
           DISPLAY "M4[" WD "]".
           EXIT PROGRAM.
       END PROGRAM PB5813A.
      *>--- test
      *> id: 1985-GR-VI_6_17_4-3
      *> rules: [1985-GR-VI.6.17.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.17.4 GR3 (THE INITIALIZE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITFILL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A        PIC X(3) VALUE "ABC".
           05  FILLER      PIC X(3) VALUE "XYZ".
           05  WS-N        PIC 9(3) VALUE 123.
       01  WS-IGRP.
           05  WS-X        USAGE INDEX.
           05  WS-C        PIC X    VALUE "Q".
       01  WS-TAB.
           05  WS-E        PIC X OCCURS 3 TIMES INDEXED BY WS-IX.
       01  WS-K            PIC 9    VALUE 0.
       01  WS-K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-IX TO 2.
           SET WS-X TO WS-IX.
           INITIALIZE WS-GRP.
           INITIALIZE WS-IGRP.
           SET WS-IX TO 1.
           SET WS-IX TO WS-X.
           SET WS-K TO WS-IX.
           DISPLAY "[" WS-GRP "]".
           DISPLAY "[" WS-C "]".
           MOVE WS-K TO WS-K-E
           DISPLAY WS-K-E.
           EXIT PROGRAM.
       END PROGRAM INITFILL.
      *>--- test
      *> id: g85_bf13_04
      *> rules: [1985-GR-VI.6.17.4-5, 1985-GR-VI.6.17.4-4, 1985-GR-VI.6.17.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.6.17.4 GR5 - without REPLACING, alphabetic,
      *> alphanumeric and alphanumeric edited items become spaces and
      *> numeric and numeric edited items become zeros, each as an
      *> elementary MOVE of SPACES or ZEROS (line 1; the edited item
      *> ZZ9.99 shows the MOVE editing: "  0.00").
      *> §1985:VI.6.17.4 GR4 - B-RED, a REDEFINES subordinate to the
      *> receiving group, is excluded, so B-ORIG keeps the spaces it was
      *> given and is not overwritten by zeros (line 2); a receiving
      *> identifier that itself has REDEFINES is initialized (line 3).
      *> §1985:VI.6.17.4 GR6 - the identifiers are processed left to
      *> right: N4 then X4 (same storage) leaves spaces (line 4), X4
      *> then N4 leaves zeros (line 5).
      *> A leg fails if a category gets the wrong figurative, if the
      *> redefining item is initialized, or if the order is reversed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1304.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A-ALPHA         PIC A(3)   VALUE "ABC".
           05  A-ALNUM         PIC X(3)   VALUE "DEF".
           05  A-AEDIT         PIC XBX.
           05  A-NUM           PIC 9(3)   VALUE 123.
           05  A-NEDIT         PIC ZZ9.99.
           05  B-ORIG          PIC X(4)   VALUE "WXYZ".
           05  B-RED REDEFINES B-ORIG.
               10  B-RED-N     PIC 9(4).
       01  N4                  PIC 9(4)   VALUE 1234.
       01  X4 REDEFINES N4     PIC X(4).
       01  A-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "GH" TO A-AEDIT.
           MOVE 4.56 TO A-NEDIT.
           INITIALIZE G1.
           MOVE A-NUM TO A-NUM-E
           DISPLAY "[" A-ALPHA "][" A-ALNUM "][" A-AEDIT "]["
               A-NUM-E "][" A-NEDIT "]".
           DISPLAY "[" B-ORIG "]".
           INITIALIZE B-RED.
           DISPLAY "[" B-ORIG "]".
           INITIALIZE N4 X4.
           DISPLAY "[" X4 "]".
           INITIALIZE X4 N4.
           DISPLAY "[" X4 "]".
           EXIT PROGRAM.
       END PROGRAM G85BF1304.
      *>--- test
      *> id: g85_bf13_05
      *> rules: [1985-SR-VI.6.17.3-1, 1985-GR-VI.6.17.4-1, 1985-GR-VI.6.17.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.17.4 GR1 - each REPLACING key word names a category
      *> of data: NUMERIC reaches only C-NUM and the table C-T, never the
      *> numeric edited C-NEDIT (line 1); ALPHANUMERIC reaches only C-ALNUM,
      *> not the alphabetic, alphanumeric edited or group items (line 2);
      *> ALPHABETIC, NUMERIC-EDITED and ALPHANUMERIC-EDITED each reach only
      *> their own item (line 3).
      *> §1985:VI.6.17.4 GR2 - each affected item receives an elementary
      *> MOVE from the sender, every occurrence of the table included
      *> (77 into PIC 9 truncates to 7 in each of C-T(1..3): [777]); an
      *> elementary identifier-1 of another category is left alone
      *> (line 4: C-NUM stays 77) and one of the named category is set
      *> (line 5: 05).
      *> §1985:VI.6.17.3 SR1 - identifier-2 and literal-1 are the
      *> sending area and identifier-1 the receiving area: SRC-N and
      *> SRC-X keep their values (line 6) while G2's items change.
      *> A leg fails if an item of another category is changed, if an
      *> occurrence is skipped or moved as a group, or if the sender is
      *> overwritten.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1305.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2.
           05  C-ALPHA         PIC A(2)  VALUE "AB".
           05  C-ALNUM         PIC X(2)  VALUE "CD".
           05  C-NUM           PIC 9(2)  VALUE 12.
           05  C-NEDIT         PIC Z9.
           05  C-AEDIT         PIC X/X.
           05  C-TAB.
               10  C-T         PIC 9 OCCURS 3 TIMES.
       01  SRC-X               PIC X(2)  VALUE "ZZ".
       01  SRC-N               PIC 9(2)  VALUE 77.
       01  C-NUM-E PIC Z9.
       01  SRC-N-E PIC Z9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 5 TO C-NEDIT.
           MOVE "PQ" TO C-AEDIT.
           MOVE "123" TO C-TAB.
           INITIALIZE G2 REPLACING NUMERIC DATA BY SRC-N.
           MOVE C-NUM TO C-NUM-E
           DISPLAY "[" C-ALPHA "][" C-ALNUM "][" C-NUM-E "]["
               C-NEDIT "][" C-AEDIT "][" C-TAB "]".
           INITIALIZE G2 REPLACING ALPHANUMERIC BY SRC-X.
           MOVE C-NUM TO C-NUM-E
           DISPLAY "[" C-ALPHA "][" C-ALNUM "][" C-NUM-E "]["
               C-NEDIT "][" C-AEDIT "][" C-TAB "]".
           INITIALIZE G2 REPLACING ALPHABETIC DATA BY "XY"
               NUMERIC-EDITED BY 3
               ALPHANUMERIC-EDITED BY "MN".
           MOVE C-NUM TO C-NUM-E
           DISPLAY "[" C-ALPHA "][" C-ALNUM "][" C-NUM-E "]["
               C-NEDIT "][" C-AEDIT "][" C-TAB "]".
           INITIALIZE C-NUM REPLACING ALPHANUMERIC BY SRC-X.
           MOVE C-NUM TO C-NUM-E
           DISPLAY "[" C-NUM-E "]".
           INITIALIZE C-NUM REPLACING NUMERIC BY 5.
           MOVE C-NUM TO C-NUM-E
           DISPLAY "[" C-NUM-E "]".
           MOVE SRC-N TO SRC-N-E
           DISPLAY "[" SRC-N-E "][" SRC-X "]".
           EXIT PROGRAM.
       END PROGRAM G85BF1305.
      *>--- test
      *> id: 1985-SR-VI_6_17_3-4
      *> rules: [1985-SR-VI.6.17.3-4]
      *>---
      *> §1985:VI.6.17.3 SR4 (THE INITIALIZE STATEMENT): "The
      *> description of the data item referenced by identifier-1 or any
      *> items subordinate to identifier-1 may not contain the
      *> DEPENDING phrase of the OCCURS clause." G's subordinate E is
      *> described OCCURS 1 TO 5 TIMES DEPENDING ON N, so INITIALIZE G
      *> breaks the rule; so does INITIALIZE E (1), whose own
      *> description holds the phrase. INITIALIZE W-X is legal. A
      *> refusal at 85 (the 2002 syntax rules drop SR4): a compiler
      *> that accepts either statement fails (kb/Work PB5088).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5088OD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  W-X PIC X(3).
       01  G.
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           INITIALIZE W-X.
           INITIALIZE G.
           INITIALIZE E (1).
           STOP RUN.
