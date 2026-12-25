      *>--- conformance-case
      *> id: code_name_a_set_and_a_sequence
      *> rules: [GR-8.3.2.3.3-p1, 2014-GR-8.3.1.1.2.2-p1,
      *>    2002-GR-8.3.1.1.2.2-p1, 2002-SR-12.2.6.2-15,
      *>    2014-SR-12.3.6.2-15, SR-12.3.7.3-15, GR-8.3.2.3.1-p2,
      *>    2014-FMT-12.3.6.1, FMT-12.3.7.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.3.3: "A code-name identifies a character code set
      *> and a collating sequence." The same sentence stands in
      *> §2014:8.3.1.1.2.2 and §2002:8.3.1.1.2.2. Which names there
      *> are is the implementor's (§2023:12.3.7.3 SR15), so the test
      *> writes SUITE-CODE-NAME; its sequence puts "A" and "0" in the
      *> other order than NATIVE.
      *> One alphabet of the code-name is used for both meanings, as
      *> Table 6 (§2023:12.3.7.4 GR7) allows.
      *> The sequence: a SORT with it puts the other of the two keys
      *> first than a SORT with NATIVE, and a relation condition under
      *> it as program collating sequence orders them as that SORT.
      *> The set: SYMBOLIC CHARACTERS ... IN takes the character at
      *> ordinal position 1 of the set, and the class condition with
      *> the alphabet-name is true, for that is a character of the set.
      *> Which set and which sequence they are is not shown.
      *> Fails if the name is refused in one of the uses, if the SORT
      *> or the relation takes the native sequence instead, or if the
      *> set lacks its own first character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS C-ALPHA.
       SPECIAL-NAMES.
           ALPHABET C-ALPHA IS SUITE-CODE-NAME
           ALPHABET N-ALPHA IS NATIVE
           SYMBOLIC CHARACTERS C-FIRST IS 1 IN C-ALPHA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR.
          05 SK PIC X.
       WORKING-STORAGE SECTION.
       01 K-LETTER PIC X VALUE "A".
       01 K-DIGIT  PIC X VALUE "0".
       01 W-FIRST  PIC X VALUE SPACE.
       01 C-SORTED PIC X VALUE SPACE.
       01 N-SORTED PIC X VALUE SPACE.
       01 LOWER    PIC X VALUE SPACE.
       01 GOT      PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS C-ALPHA
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE
           MOVE GOT TO C-SORTED
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS N-ALPHA
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE
           MOVE GOT TO N-SORTED
           IF C-SORTED = N-SORTED
               DISPLAY "SORT: AS NATIVE"
           ELSE
               DISPLAY "SORT: NOT AS NATIVE"
           END-IF
           IF K-LETTER < K-DIGIT
               MOVE K-LETTER TO LOWER
           ELSE
               MOVE K-DIGIT TO LOWER
           END-IF
           IF C-SORTED = LOWER
               DISPLAY "RELATION: AS THE SORT"
           ELSE
               DISPLAY "RELATION: NOT AS THE SORT"
           END-IF
           MOVE C-FIRST TO W-FIRST
           IF W-FIRST IS C-ALPHA
               DISPLAY "CHARACTER 1: IN THE SET"
           ELSE
               DISPLAY "CHARACTER 1: NOT IN THE SET"
           END-IF
           STOP RUN.
       FEED.
           MOVE K-LETTER TO SK
           RELEASE SR
           MOVE K-DIGIT TO SK
           RELEASE SR.
       TAKE.
           RETURN SF AT END CONTINUE END-RETURN
           MOVE SK TO GOT
           RETURN SF AT END CONTINUE END-RETURN.
