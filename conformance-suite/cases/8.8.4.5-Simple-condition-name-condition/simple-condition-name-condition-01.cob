      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6265_level88_unsigned_wide_comp5_85
      *> rules: [GR-8.8.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6265 negative: a condition-name over a 25-digit
      *> item is a 2002 program. COBOL-85 limits a fixed-point item
      *> and a numeric literal to 18 digits (COBOL0802), so the item
      *> and the VALUE the golden
      *> pb6265_level88_unsigned_wide_comp5 tests are refused at
      *> --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6265NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U    PIC 9(25) VALUE 1.
          88 U-BIG VALUE 1000000000000000000000.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U-BIG
               DISPLAY "BIG"
           END-IF
           STOP RUN.
      *>--- test
      *> id: pb6265_level88_unsigned_wide_comp5
      *> rules: [GR-8.8.4.5.3-1, GR-8.8.4.5.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6265 - a condition-name test over an unsigned
      *> 16-byte COMP-5 conditional variable whose VALUE has 19 or
      *> more digits is the SAME comparison as the relation of that
      *> variable with the VALUE.
      *> §2023:8.8.4.5.3 GR2: "The rules for comparing a conditional
      *> variable with a condition-name value are the same as those
      *> specified for relation conditions."
      *> §2023:8.8.4.2.4: "For operands whose class is numeric, a
      *> comparison is made with respect to the algebraic value of
      *> the operands regardless of the manner in which their usage
      *> is described."
      *> The value 10 to the 21st has 22 digits, past the 18 that a
      *> 64-bit carrier holds, so the variable is read as an
      *> unsigned 128-bit value and the condition-name VALUE as a
      *> signed one; the test must compare by algebraic value, not
      *> by a raw operator between the two carriers.
      *> §2023:8.8.4.5.3 GR1/GR2 with a THRU range: the values and
      *> range ends are inclusive ("including the end values").
      *> Expected values: U = 10**21. U-EQ = U: TRUE. U-OTHER =
      *> 10**21 + 1: FALSE. U-RNG 5 THRU 2*10**21 holds U: TRUE.
      *> U-ABOVE (10**21 + 1) THRU 2*10**21 excludes U: FALSE.
      *> U-LIST 1 or 10**21: TRUE. U-ZERO (ZERO is the numeric
      *> value 0, §2023:8.3.3.6.4 GR4): FALSE. SS = 12345678901234567890.25:
      *> SS-A equal: TRUE. SS-B from .26 up: FALSE. SS-C .01 THRU
      *> the value, inclusive: TRUE. SS-Z: FALSE.
      *> After SET U-OTHER TO TRUE (§2023:14.9.39.4 GR6) U holds
      *> 10**21 + 1: U-OTHER TRUE, U-EQ FALSE, U-ABOVE TRUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6265LV88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U    PIC 9(25) COMP-5 VALUE 1000000000000000000000.
          88 U-EQ    VALUE 1000000000000000000000.
          88 U-OTHER VALUE 1000000000000000000001.
          88 U-RNG   VALUE 5 THRU 2000000000000000000000.
          88 U-ABOVE VALUE 1000000000000000000001 THRU
                           2000000000000000000000.
          88 U-LIST  VALUE 1, 1000000000000000000000.
          88 U-ZERO  VALUE ZERO.
       01 SS   PIC 9(20)V99 COMP-5 VALUE 12345678901234567890.25.
          88 SS-A    VALUE 12345678901234567890.25.
          88 SS-B    VALUE 12345678901234567890.26 THRU
                           99999999999999999999.99.
          88 SS-C    VALUE 0.01 THRU 12345678901234567890.25.
          88 SS-Z    VALUE ZERO.
       PROCEDURE DIVISION.
           IF U-EQ
               DISPLAY "U-EQ TRUE"
           ELSE
               DISPLAY "U-EQ FALSE"
           END-IF
           IF U-OTHER
               DISPLAY "U-OTHER TRUE"
           ELSE
               DISPLAY "U-OTHER FALSE"
           END-IF
           IF U-RNG
               DISPLAY "U-RNG TRUE"
           ELSE
               DISPLAY "U-RNG FALSE"
           END-IF
           IF U-ABOVE
               DISPLAY "U-ABOVE TRUE"
           ELSE
               DISPLAY "U-ABOVE FALSE"
           END-IF
           IF U-LIST
               DISPLAY "U-LIST TRUE"
           ELSE
               DISPLAY "U-LIST FALSE"
           END-IF
           IF U-ZERO
               DISPLAY "U-ZERO TRUE"
           ELSE
               DISPLAY "U-ZERO FALSE"
           END-IF
           IF NOT U-EQ
               DISPLAY "NOT-U-EQ TRUE"
           ELSE
               DISPLAY "NOT-U-EQ FALSE"
           END-IF
           IF SS-A
               DISPLAY "SS-A TRUE"
           ELSE
               DISPLAY "SS-A FALSE"
           END-IF
           IF SS-B
               DISPLAY "SS-B TRUE"
           ELSE
               DISPLAY "SS-B FALSE"
           END-IF
           IF SS-C
               DISPLAY "SS-C TRUE"
           ELSE
               DISPLAY "SS-C FALSE"
           END-IF
           IF SS-Z
               DISPLAY "SS-Z TRUE"
           ELSE
               DISPLAY "SS-Z FALSE"
           END-IF
           SET U-OTHER TO TRUE
           IF U-OTHER
               DISPLAY "SET U-OTHER TRUE"
           ELSE
               DISPLAY "SET U-OTHER FALSE"
           END-IF
           IF U-EQ
               DISPLAY "SET U-EQ TRUE"
           ELSE
               DISPLAY "SET U-EQ FALSE"
           END-IF
           IF U-ABOVE
               DISPLAY "SET U-ABOVE TRUE"
           ELSE
               DISPLAY "SET U-ABOVE FALSE"
           END-IF
           GOBACK.
       END PROGRAM PB6265LV88.
      *>--- test
      *> id: l1_value_thru_through_equivalent
      *> rules: [GR-8.8.4.5.3-1, SR-13.18.63.3-28]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR28 — "The words THROUGH and THRU are
      *> equivalent." — printed in the FORMAT 3 (condition-name) block;
      *> SR36 imports it into FORMAT 5, whose content-validation entry
      *> is a DECLINED feature here and so is not exercised.
      *>
      *> An EQUIVALENCE rule is testable only in BOTH directions on the
      *> SAME entry shape: declare the condition-name twice over one
      *> conditional variable, once with each word, and assert the two
      *> membership images are identical. That fails if EITHER spelling
      *> drifts. ⛔ Each line also PRINTS the shared image, so it cannot
      *> pass VACUOUSLY: two condition-names that were both always
      *> false would still compare equal, and "FFFFFFFFFF" is not the
      *> derived image.
      *>
      *> Before this golden NOT ONE program in the corpus wrote the
      *> word THROUGH in a VALUE clause — every level-88 range on disk
      *> spells it THRU, so the THROUGH half of the rule was untested.
      *>
      *> DERIVED EXPECTATIONS — from the rule text, not from a run.
      *> §2023:13.18.63.4 GR18 sends the range to §2023:14.7.8, whose GR1
      *> makes a numeric range include "literal-1, literal-2, and all
      *> algebraic values between literal-1 and literal-2"; §2023:8.8.4.5.3
      *> GR1 tests the conditional variable "within the specified range
      *> or ranges, including the end values" and GR3 makes the test
      *> true when one of the values equals the variable. §2023:13.18.63.3
      *> SR26 a) requires literal-2 < literal-3, which 1 < 5, 1 < 2 and
      *> 8 < 9 satisfy. Position p of each image is the verdict for
      *> CV = p - 1, so with CV walking 0 … 9:
      *>   RANGE  1 THRU 5 is true at 1,2,3,4,5 (ENDS INCLUDED) and
      *>          false at 0 and at 6 … 9  =>  FTTTTTFFFF
      *>   LIST   two ranges in one clause, 1 THRU 2 and 8 THRU 9, is
      *>          true at 1,2,8,9 and false elsewhere  =>  FTTFFFFFTT
      *> The LIST arm matters because it puts the word in its SECOND
      *> occurrence inside one VALUE clause, and because a range that
      *> swallowed the rest of the list would print FTTTTTTTTT.
      *>
      *> The production carries no version predicate, so the row is
      *> 85/2002/2014/2023; the edition-floor twin
      *> 85/l1_value_thru_through_equivalent_85 is the copy that goes
      *> red if the word is ever edition-gated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VTH28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC 9 VALUE 0.
           88  CV-THRU     VALUE 1 THRU 5.
           88  CV-THROUGH  VALUE 1 THROUGH 5.
       01  DV PIC 9 VALUE 0.
           88  DV-THRU     VALUE 1 THRU 2 8 THRU 9.
           88  DV-THROUGH  VALUE 1 THROUGH 2 8 THROUGH 9.
       01  S-THRU     PIC X(10) VALUE SPACES.
       01  S-THROUGH  PIC X(10) VALUE SPACES.
       01  L-THRU     PIC X(10) VALUE SPACES.
       01  L-THROUGH  PIC X(10) VALUE SPACES.
       01  I  PIC 99 VALUE 0.
       01  P  PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 0 BY 1 UNTIL I > 9
               COMPUTE P = I + 1
               MOVE I TO CV
               MOVE I TO DV
               MOVE "F" TO S-THRU(P:1)
               MOVE "F" TO S-THROUGH(P:1)
               MOVE "F" TO L-THRU(P:1)
               MOVE "F" TO L-THROUGH(P:1)
               IF CV-THRU
                   MOVE "T" TO S-THRU(P:1)
               END-IF
               IF CV-THROUGH
                   MOVE "T" TO S-THROUGH(P:1)
               END-IF
               IF DV-THRU
                   MOVE "T" TO L-THRU(P:1)
               END-IF
               IF DV-THROUGH
                   MOVE "T" TO L-THROUGH(P:1)
               END-IF
           END-PERFORM
           IF S-THRU = S-THROUGH
               DISPLAY "SR28-RANGE=OK " S-THRU
           ELSE
               DISPLAY "SR28-RANGE=BAD " S-THRU " " S-THROUGH
           END-IF
           IF L-THRU = L-THROUGH
               DISPLAY "SR28-LIST=OK " L-THRU
           ELSE
               DISPLAY "SR28-LIST=BAD " L-THRU " " L-THROUGH
           END-IF
           GOBACK.
       END PROGRAM L1VTH28.
      *>--- test
      *> id: pb1477_cond88_odo_figurative
      *> rules: [GR-8.8.4.5.3-2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1477 - a level-88 condition-name on an occurs-depending group item compares
      *> the conditional variable at its CURRENT extent, exactly as the relation condition does.
      *> ISO 1989:2023 8.8.4.5.3 GR2: "The rules for comparing a conditional variable with a
      *> condition-name value are the same as those specified for relation conditions."
      *> 13.18.38.4 GR8 a): when an occurs-depending group item is referenced and the object is
      *> outside the group, "only that part of the table area that is specified by the value of
      *> the data item referenced by data-name-1 at the start of the operation will be used".
      *> 8.3.3.6.4 GR2 repeats a figurative constant to "the number of character positions in the
      *> associated data item" - here the group as referenced, i.e. N character positions.
      *> Before the fix the 88's figurative VALUE was repeated to the group's MAXIMUM size (5)
      *> while the group was read at its current size, so every leg marked (*) printed F.
      *> Expected values, derived (GV holds "XXYYY"; N selects the part compared):
      *>  N=2 "XX": GV = ALL "X" T; 88 ALL "X" T (*); 88 ALL "XX" T (*);
      *>            88 ALL "X" THRU "Z" T (*) ("XX" >= "XX"); EVALUATE WHEN GV-ALLX T (*)
      *>  N=3 "XXY": 88 ALL "X" F; GV = ALL "X" F (the control: the extent is really read)
      *>  N=2 HIGH-VALUES moved: 88 VALUE HIGH-VALUE T (*); 88 VALUE ALL "X" F
      *>  N=2 "  ": 88 VALUE SPACES T; 88 VALUE ZERO F
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1477ODO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 GV.
          88 GV-ALLX   VALUE ALL "X".
          88 GV-ALLXX  VALUE ALL "XX".
          88 GV-RNGX   VALUE ALL "X" THRU "Z".
          88 GV-HI     VALUE HIGH-VALUE.
          88 GV-SP     VALUE SPACES.
          88 GV-ZR     VALUE ZERO.
          05 GE PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE ALL "Y" TO GV.
           MOVE 2 TO N.
           MOVE ALL "X" TO GV.
           IF GV = ALL "X" DISPLAY "N2-REL-ALLX T"
                      ELSE DISPLAY "N2-REL-ALLX F" END-IF.
           IF GV-ALLX DISPLAY "N2-88-ALLX T"
                ELSE DISPLAY "N2-88-ALLX F" END-IF.
           IF GV-ALLXX DISPLAY "N2-88-ALLXX T"
                 ELSE DISPLAY "N2-88-ALLXX F" END-IF.
           IF GV-RNGX DISPLAY "N2-88-RNGX T"
                ELSE DISPLAY "N2-88-RNGX F" END-IF.
           EVALUATE TRUE
               WHEN GV-ALLX DISPLAY "N2-EVAL-ALLX T"
               WHEN OTHER DISPLAY "N2-EVAL-ALLX F"
           END-EVALUATE.
           MOVE 3 TO N.
           IF GV-ALLX DISPLAY "N3-88-ALLX T"
                ELSE DISPLAY "N3-88-ALLX F" END-IF.
           IF GV = ALL "X" DISPLAY "N3-REL-ALLX T"
                      ELSE DISPLAY "N3-REL-ALLX F" END-IF.
           MOVE 2 TO N.
           MOVE HIGH-VALUES TO GV.
           IF GV-HI DISPLAY "N2-88-HI T"
              ELSE DISPLAY "N2-88-HI F" END-IF.
           IF GV-ALLX DISPLAY "N2-HI-88-ALLX T"
                ELSE DISPLAY "N2-HI-88-ALLX F" END-IF.
           MOVE SPACES TO GV.
           IF GV-SP DISPLAY "N2-88-SP T"
              ELSE DISPLAY "N2-88-SP F" END-IF.
           IF GV-ZR DISPLAY "N2-88-ZR T"
              ELSE DISPLAY "N2-88-ZR F" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB1477ODO.
      *>--- test
      *> id: l1_value_values_equivalent
      *> rules: [GR-8.8.4.5.3-3, SR-13.18.63.3-17]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR17 — "The words VALUE and VALUES are
      *> equivalent." — printed in the FORMAT 2 (table) block; SR24
      *> ("Syntax rules 10 and 17 above apply") imports it into
      *> FORMAT 3, the condition-name format, so both are exercised.
      *>
      *> An EQUIVALENCE rule is testable only in BOTH directions on
      *> the SAME entry shape: write the entry once with each word and
      *> assert the two results are identical. That is stronger than
      *> pinning one answer, because it fails if EITHER spelling
      *> drifts. ⛔ Each line also PRINTS the shared value, so the
      *> assertion cannot pass VACUOUSLY — two tables both left as
      *> spaces would compare equal just as well.
      *>
      *> §2023:5.2.3 (Optional words) makes IS and ARE optional — they are
      *> shown "in uppercase and not underlined" in the §2023:13.18.63.2
      *> figures — so all four heads below are legal COBOL. G-C vs
      *> G-D differ in EXACTLY the one word the rule is about; G-A vs
      *> G-B are the pair the figure prints.
      *>
      *> DERIVED EXPECTATIONS — from the rule text, not from a run:
      *>  T1 §2023:13.18.63.4 GR12 initializes the element named by
      *>     subscript-1 (= 1) to "AB"; GR13 reuses the literal until
      *>     the element named by subscript-2 (= 3) is initialized, so
      *>     all three elements hold "AB"  =>  "ABABAB".
      *>  T2 Two literals over four elements: GR12 gives element 1
      *>     "A" and element 2 "B" (consecutive elements take
      *>     successive occurrences of literal-1); GR13 reuses the
      *>     list in order through element 4  =>  "ABAB". This is the
      *>     shape where a "VALUES means a list, VALUE means one
      *>     literal" misreading would show, so the equivalence is
      *>     asserted on it too.
      *>  C-IN / C-OUT §2023:8.8.4.5.3 GR3 — the test is true if one of the
      *>     values of the condition-name equals its conditional
      *>     variable. CV = 3 is one of {1,2,3} => T; 7 is not => F.
      *>     The FALSE leg is what stops an always-true condition-name
      *>     from passing this golden.
      *>
      *> The Format-2 (table) VALUE clause is a COBOL-2002
      *> introduction, so this row's editions are 2002/2014/2023. The
      *> gate-boundary twin is 2002/l1_value_values_equivalent_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VAL17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> Format 2, one literal over three elements — four legal heads.
       01  G-A.
           05  TA PIC X(2) OCCURS 3 VALUE IS "AB" FROM (1) TO (3).
       01  G-B.
           05  TB PIC X(2) OCCURS 3 VALUES ARE "AB" FROM (1) TO (3).
       01  G-C.
           05  TC PIC X(2) OCCURS 3 VALUE "AB" FROM (1) TO (3).
       01  G-D.
           05  TD PIC X(2) OCCURS 3 VALUES "AB" FROM (1) TO (3).
      *> Format 2, a two-literal list reused over four elements.
       01  G-E.
           05  TE PIC X OCCURS 4 VALUE "A" "B" FROM (1) TO (4).
       01  G-F.
           05  TF PIC X OCCURS 4 VALUES "A" "B" FROM (1) TO (4).
      *> Format 3 (SR24 imports SR17) — the same list, both words.
       01  CVA PIC 9 VALUE 3.
           88  CNA VALUE 1 2 3.
       01  CVB PIC 9 VALUE 3.
           88  CNB VALUES 1 2 3.
       01  R-A PIC X VALUE "F".
       01  R-B PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           IF G-A = G-B AND G-A = G-C AND G-A = G-D
               DISPLAY "SR17-T1=OK " G-A
           ELSE
               DISPLAY "SR17-T1=BAD " G-A " " G-B " " G-C " " G-D
           END-IF
           IF G-E = G-F
               DISPLAY "SR17-T2=OK " G-E
           ELSE
               DISPLAY "SR17-T2=BAD " G-E " " G-F
           END-IF
           MOVE "F" TO R-A
           MOVE "F" TO R-B
           IF CNA MOVE "T" TO R-A END-IF
           IF CNB MOVE "T" TO R-B END-IF
           IF R-A = R-B
               DISPLAY "SR17-C-IN=OK " R-A
           ELSE
               DISPLAY "SR17-C-IN=BAD " R-A " " R-B
           END-IF
           MOVE 7 TO CVA
           MOVE 7 TO CVB
           MOVE "F" TO R-A
           MOVE "F" TO R-B
           IF CNA MOVE "T" TO R-A END-IF
           IF CNB MOVE "T" TO R-B END-IF
           IF R-A = R-B
               DISPLAY "SR17-C-OUT=OK " R-A
           ELSE
               DISPLAY "SR17-C-OUT=BAD " R-A " " R-B
           END-IF
           GOBACK.
       END PROGRAM L1VAL17.
