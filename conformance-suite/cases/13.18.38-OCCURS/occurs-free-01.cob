*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1265-occurs-depending-without-to
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 13.18.38.2 Format 2 prints "OCCURS integer-1 TO integer-2 TIMES
      *> DEPENDING ON data-name-1" with no part bracketed; the optional TO is Format 3's (the report
      *> writer). OCCURS 5 DEPENDING ON N is in no data-division format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
           05 T PIC X OCCURS 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1265-occurs-dynamic-phrase-repeated
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 13.18.38.2 Format 4 prints [ CAPACITY IN data-name-3 ] [ FROM
      *> integer-4 ] [ TO integer-5 ] [ INITIALIZED ], each phrase once. FROM 1 FROM 4 used to bind
      *> the last value in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265NR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1 FROM 4.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1265-occurs-dynamic-phrases-reordered
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 5.2.1: "The words, phrases, clauses, punctuation, and operands in
      *> each general format shall be written in the compilation group in the sequence given in
      *> the general format"; Format 4 prints FROM before TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265NO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T PIC X OCCURS DYNAMIC TO 5 FROM 1.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1265-occurs-step-in-working-storage
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 13.18.38.2: STEP integer-3 exists only in Format 3, the report-writer
      *> format of a report group description entry; a working-storage entry has no such phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T PIC X OCCURS 5 STEP 2.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1265-occurs-to-without-depending
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 13.18.38.2: TO without DEPENDING is Format 3 only (and even there
      *> 13.18.38.3 SR24 pairs them). OCCURS 2 TO 5 used to bind silently as a FIXED 5 table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265NT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T PIC X OCCURS 2 TO 5.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1265_occurs_printed_formats
*> rules: [FMT-13.18.38.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1265 - ISO 13.18.38.2's data-division formats, each written in full and in
      *> its printed order, beside the negatives pb1265-occurs-* (a superset parse narrowed at
      *> bind time). Format 1: T1 OCCURS 3 TIMES. Format 2: T2 OCCURS 1 TO 4 TIMES DEPENDING ON
      *> N2 - N2 = 2, so the group R2 holds 2 occurrences (13.18.38.4 GR8) and MOVE "WXYZ" TO R2
      *> keeps WX. Format 4: CAPACITY IN, FROM, TO and INITIALIZED, all four once and in the
      *> printed order (5.2.1) - the capacity register C4 starts at FROM 2 (13.18.38.4 GR16).
      *> Fails if a conforming format is refused, or the extents are wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1265OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
           05 T1 PIC X OCCURS 3 TIMES.
       01 N2 PIC 9 VALUE 2.
       01 R2.
           05 T2 PIC X OCCURS 1 TO 4 TIMES DEPENDING ON N2.
       01 R4.
           05 T4 PIC X OCCURS DYNAMIC CAPACITY IN C4 FROM 2 TO 9
                 INITIALIZED.
       PROCEDURE DIVISION.
           MOVE "ABC" TO R1
           MOVE "WXYZ" TO R2
           DISPLAY "R1=" R1 " R2=" R2 " C4=" C4
           GOBACK.
END PROGRAM PB1265OK.
*>--- test
*> id: pb4173-occurs-alphanumeric-literal-then-times
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
      *> kb/Work PB4173 - ISO 13.18.38.2 prints "OCCURS integer-2 TIMES": the occurrence count is an integer,
      *> and an alphanumeric literal is none (8.3.3.1: each literal possesses a class and category). The one
      *> fault is the "A". The parse-error recovery returned from the OCCURS clause at the refused operand,
      *> and the clause's own TIMES was met by the entry's clause list as a clause of its own: a false
      *> COBOL1941 "TIMES is not a clause of the data description entry" after the true COBOL5506. The
      *> recovery now discards the rest of the entry to its period (the count is pinned by
      *> ParseRecoveryUnitTailTests).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4173OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T PIC X OCCURS "A" TIMES.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb4301-misspelled-occurs-before-an-integer
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
*> kb/Work PB4301. ISO 13.18.38.2 prints Format 1 as OCCURS integer-2 TIMES
*>   cite.py: OK  13.18.38.2  (General formats) - "integer-2 TIMES"
*> and a data description entry takes only the clauses of its general format (ISO 5.2.1, cite.py OK 5.2.1). OCURS
*> below is no clause, and the integer after it is the end of the unrecognized run the data division's form of the
*> error production cannot hold (the next entry's level-number may stand there). The refusal names OCURS, the word
*> the run opens with, once: not the bare COBOL0001 at the 3, and not a second refusal of the TIMES as a clause of a
*> level-3 entry the program does not hold.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4301MISSPELT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-C PIC 9(3) OCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
*>--- test
*> id: pb4301-occurs-to-without-integer-2
*> rules: [FMT-13.18.38.2]
*> portable: unverified
*>---
*> kb/Work PB4301. ISO 13.18.38.2 prints Format 2 as OCCURS integer-1 TO integer-2 TIMES
*>   cite.py: OK  13.18.38.2  (General formats) - "integer-1 TO integer-2"
*> so the TO requires integer-2 before TIMES. OCCURS 0 TO TIMES below omits it: the OCCURS clause is incomplete, and
*> the refusal stands at the TIMES, naming the operand the position takes. It fails if the report blames the TO as a
*> word that is no clause of the entry (COBOL1941: a word of the clause itself), or is the bare COBOL0001.
*> From 2002 the operand is an integer literal or an integer constant-name (13.10.3 SR2), so the refusal names both;
*> COBOL-85 has no constant-name, and its refusal is pb4435-occurs-bound-omitted-at-85 (kb/Work PB4435).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4301OCCURS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-E PIC 9(3) VALUE 5.
01 W-G.
    05 W-C PIC 9(3) OCCURS 0 TO TIMES DEPENDING ON W-E.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
*>--- test
*> id: w70c_pb1268_dynamic_table_bound_subscript
*> rules: [GR-13.18.38.4-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1268 — EC-BOUND-SUBSCRIPT ON A DYNAMIC-CAPACITY TABLE'S ELEMENT REFERENCES.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 8.5.1.9.2 "When a data item in a dynamic-capacity table is referenced as a sending
      *>     operand, the result of the operation is the same as for a fixed-capacity table whose number of
      *>     occurrences is the current capacity of the table" -> OK §2023:8.5.1.9.2
      *>   cite.py --check 8.4.2.3.4 "If the value of the subscript is not a positive integer or is less than one or
      *>     is greater than the highest permissible occurrence number, the EC-BOUND-SUBSCRIPT exception condition
      *>     is set to exist" -> OK §2023:8.4.2.3.4 GR2
      *> A RECEIVING subscript past the current capacity GROWS the table (§2023:8.5.1.9.3) and is no condition; a
      *> receiving subscript below one is not a growth case, so the fixed-table rule applies to it.
      *> Dynamic-capacity tables are a COBOL-2023 introduction, so the construct has no earlier-edition copy.
      *>
      *> WHY EACH LEG CAN FAIL (the pre-PB1268 build raised for the fixed table FR only):
      *>   1  DISPLAY FR(I), I = 5, a FIXED table of 2       -> RAISED EC-BOUND-SUBSCRIPT (the control)
      *>   2  DISPLAY R(I), current capacity 2 (sending)     -> RAISED EC-BOUND-SUBSCRIPT
      *>   3  MOVE "Q" TO R(Z), Z = 0 (receiving, below one) -> RAISED EC-BOUND-SUBSCRIPT
      *>   4  MOVE "W" TO R(3) (receiving, past capacity)    -> no condition; the table grows to 3: [W], RCAP 3
      *>   5  CNT = 03.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CDYNSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(3) VALUE 5.
       01 Z PIC S9(3) VALUE 0.
       01 T.
          05 R PIC X OCCURS DYNAMIC CAPACITY IN RCAP FROM 2 TO 9.
       01 F.
          05 FR PIC X OCCURS 2.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P.
           ADD 1 TO CNT
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "1 [" FR(I) "]"
           DISPLAY "2 [" R(I) "]"
           MOVE "Q" TO R(Z)
           MOVE "W" TO R(3)
           DISPLAY "4 [" R(3) "] " RCAP
           DISPLAY "5 CNT=" CNT
           GOBACK.
END PROGRAM W70CDYNSUB.
*>--- test
*> id: pb1267_dyn_initialized_seed
*> rules: [GR-13.18.38.4-14, GR-13.18.38.4-18, DOC-A.1-61]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1267 - an element a STATEMENT creates in a dynamic-capacity table whose OCCURS says
      *> INITIALIZED is initialized "as though they had been the subject of a statement of the form
      *> INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT" (ISO 8.5.1.9.5; 13.18.38.4 GR18), NOT from
      *> the initial-state recipe:
      *> - a VALUE-less NUMERIC-EDITED leaf receives "Figurative constant ZEROES" (14.9.20.4 GR6 c) by MOVE,
      *>   i.e. its EDITED zero: ZZ9 -> "  0", $Z9.99 -> "$ 0.00", 999- -> "000 ", 99/99 -> "00/00";
      *> - a GROUP-level VALUE is not an INITIALIZE sender (GR5 c) 1. b names "a data-item format VALUE clause
      *>   ... in the data description entry of the elementary data item"), so RG's leaves take their own
      *>   default, spaces;
      *> - an elementary VALUE is the sender GR6 a) 3. derives from it: RV = 42.
      *> Occurrence 1 is the table's OPENING occurrence (FROM 1) - initial state, so its group VALUE "GV"
      *> applies (13.18.63.4 GR5). Occurrence 2 is created by the MOVE, occurrence 3 by SET ... UP BY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1267-DYN-INITIALIZED-SEED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 R OCCURS DYNAMIC CAPACITY IN RCAP FROM 1 INITIALIZED.
             10 RX PIC X.
             10 RE1 PIC ZZ9.
             10 RE2 PIC $Z9.99.
             10 RE3 PIC 999-.
             10 RDT PIC 99/99.
             10 RG VALUE "GV".
                15 RG1 PIC X.
                15 RG2 PIC X.
             10 RV PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "O1=[" RG (1) "][" RV (1) "]".
           MOVE "A" TO RX (2).
           DISPLAY "C2=[" RX (2) "][" RE1 (2) "][" RE2 (2) "][" RE3 (2)
                   "][" RDT (2) "][" RG (2) "][" RV (2) "]".
           SET RCAP UP BY 1.
           DISPLAY "C3=[" RX (3) "][" RE1 (3) "][" RE2 (3) "][" RE3 (3)
                   "][" RDT (3) "][" RG (3) "][" RV (3) "]".
           GOBACK.
END PROGRAM PB1267-DYN-INITIALIZED-SEED.
*>--- test
*> id: pb500_format1_value_dynamic_table
*> rules: [GR-13.18.38.4-16, GR-14.6.2.3.2-L2.6]
*> accept: [2014]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB500F1DYN.
      *> kb/Work PB500 - A **FORMAT 1** VALUE ON OR UNDER AN OCCURS DYNAMIC ENTRY IS CONFORMING SOURCE,
      *> and 13.18.63.4 GR16's VALUE-derived initial capacity DOES NOT REACH IT.
      *>
      *> A COBOL1528 refusal used to reject this file outright, citing GR16 and reading its subrule (b)
      *> ("If no TO phrase is specified in the VALUE clause, the initial capacity is set equal to the
      *> expected capacity specified in the OCCURS clause") as covering a Format 1 "VALUE IS literal-1",
      *> which trivially has no TO phrase.  IT DOES NOT.  GR16 sits under the FORMAT 2 general-rule heading
      *> (GR11-GR16), and 13.18.63 states cross-band application EXPLICITLY and in ONE direction only -
      *> GR11 ("General rules 1, 2, 3, 4, 5, 6, 7, 8, and 10 above apply"), GR17, GR21 and GR24 all import
      *> FORMAT 1 rules INTO a later band, and nothing imports GR12-GR16 back into FORMAT 1.  The syntax
      *> rules settle it independently: 13.18.63.3 SR22 ("A VALUE clause without the TO phrase shall not be
      *> specified in the same entry as an OCCURS clause with a DYNAMIC phrase but no TO phrase, or in any
      *> entry subordinate to such an OCCURS clause") is the rule that keeps GR16b from having no operand,
      *> and it too is FORMAT 2 (band SR16-SR23) with no FORMAT 1 counterpart.  13.18.38.3 forbids a VALUE
      *> on a Format 4 entry nowhere.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, and were written down before the confirming run:
      *>   CAPACITY - 14.6.2.3.2 item 6, "For each dynamic-capacity table, except where the table is
      *>     defined by an elementary entry with a VALUE clause, the capacity of the table is set to the
      *>     minimum capacity specified in the corresponding OCCURS clause", with 13.18.38.4 GR16,
      *>     "Integer-4 is the minimum capacity of the table.  If integer-4 is absent, a value of zero is
      *>     assumed for it."  The item-6 EXCEPTION is the carve-out that lets a GR16-derived (FORMAT 2)
      *>     capacity survive this step; for a Format 1 VALUE it changes nothing either way, because
      *>     8.5.1.9.1 gives the same number from the other side - "The current capacity of a
      *>     dynamic-capacity table may be initialized explicitly in the FROM phrase of the OCCURS clause
      *>     or implicitly in the VALUE clause.  If neither is specified, the current capacity is
      *>     initialized to zero" - and GR16 is the only "implicitly in the VALUE clause" mechanism there
      *>     is.  FROM, or zero, both ways.
      *>   CONTENT - 13.18.63.4 GR9, "A VALUE clause specified in a data description entry that contains an
      *>     OCCURS clause or in an entry that is subordinate to an OCCURS clause causes every occurrence
      *>     of the associated data item to be assigned the specified value", reinforced by 13.18.38.4 GR1
      *>     (band "FORMATS 1, 2 AND 4" - Format 4 IS the dynamic-capacity table): "Except for the OCCURS
      *>     clause itself, all data description clauses associated with an item whose description includes
      *>     an OCCURS clause apply to each occurrence of the item described."
      *>   GROWTH - 8.5.1.9.5, "If the INITIALIZED phrase is specified in the OCCURS clause of a
      *>     dynamic-capacity table, any elementary items not referenced as receiving operands in a
      *>     statement that creates new elements in that table are first initialized as though they had
      *>     been the subject of a statement of the form INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO
      *>     DEFAULT."
      *>
      *> LINE 1  THE ELEMENTARY ARM.  E-TAB is an elementary dynamic entry carrying its own Format 1
      *>         VALUE.  Capacity is the OCCURS minimum 3 - NOT the expected capacity 9, which is only the
      *>         8.5.1.9.6 EC-BOUND-OVERFLOW ceiling - and 13.18.63.4 GR9 gives all three occurrences the value 7,
      *>         displayed through PIC 9(3) as 007.                     -> 1[0000000003][007|007]
      *> LINE 2  THE GROUP ARM, WITH AN OCCURS TO.  The VALUEs are on entries SUBORDINATE to the dynamic
      *>         entry, the half of GR9 that says "or in an entry that is subordinate to an OCCURS
      *>         clause".  Capacity is the minimum 2; each occurrence composes AB and 4.
      *>                                                                -> 2[0000000002][AB4|AB4]
      *> LINE 3  THE SAME CONSTRUCT WITH NO OCCURS TO - and therefore THE SAME ANSWER.  This line is the
      *>         two-arm witness: the retired refusal fired on line 2 and not on line 3, so one optional
      *>         phrase decided whether identical source compiled.      -> 3[0000000002][AB4|AB4]
      *> LINE 4  NO FROM PHRASE AT ALL.  13.18.38.4 GR16's "If integer-4 is absent, a value of zero is
      *>         assumed for it" makes the minimum 0, so the table opens EMPTY and GR9's "every occurrence"
      *>         is no occurrence.                                      -> 4[0000000000]
      *> LINE 5  GROWTH SEEDS FROM THE SAME VALUE.  A SET raises the capacity to 2; INITIALIZED is written,
      *>         so 8.5.1.9.5 initializes the two new occurrences ALL TO VALUE - both are V.
      *>                                                                -> 5[0000000002][V|V]
      *> LINE 6  BOTH FORMATS OVER ONE DYNAMIC TABLE.  X-A carries a Format 1 VALUE and X-B a Format 2 one.
      *>         GR16a applies to X-B alone and raises the initial capacity to subscript-2 = 4 ("provided
      *>         that this value does not lie outside the range defined by the minimum and expected
      *>         capacity specified in the OCCURS clause" - 4 lies inside [1, 8]).  Over those 4
      *>         occurrences GR9 gives X-A the value Z and GR12/GR13 give X-B the value Q.
      *>         The retired refusal rejected this file on X-A's Format 1 VALUE alone, taking the Format 2
      *>         capacity derivation down with it.                      -> 6[0000000004][ZQ|ZQ]
      *> LINE 7  14.6.2.3.2 item 6's SECOND sentence at INITIAL STATE, with no VALUE anywhere: "If the
      *>         INITIALIZED keyword is present in the OCCURS clause, all the occurrences, if any, of the
      *>         table are then initialized."  The minimum 2 occurrences exist, and 8.5.1.9.5 initializes
      *>         them "as though they had been the subject of a statement of the form INITIALIZE ... WITH
      *>         FILLER ALL TO VALUE THEN TO DEFAULT" - with no VALUE to take, TO DEFAULT gives the
      *>         category defaults, spaces for PIC X(2) and zero for PIC 9.       -> 7[0000000002][  /0|  /0]
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-GRP.
          05 E-TAB PIC 9(3) OCCURS DYNAMIC CAPACITY IN E-CAP
             FROM 3 TO 9 VALUE 7.
       01 N-GRP.
          05 N-TAB OCCURS DYNAMIC CAPACITY IN N-CAP FROM 2 TO 10.
             10 N-A PIC X(2) VALUE "AB".
             10 N-B PIC 9    VALUE 4.
       01 O-GRP.
          05 O-TAB OCCURS DYNAMIC CAPACITY IN O-CAP FROM 2.
             10 O-A PIC X(2) VALUE "AB".
             10 O-B PIC 9    VALUE 4.
       01 Z-GRP.
          05 Z-TAB PIC X OCCURS DYNAMIC CAPACITY IN Z-CAP INITIALIZED
             VALUE "V".
       01 X-GRP.
          05 X-TAB OCCURS DYNAMIC CAPACITY IN X-CAP FROM 1 TO 8.
             10 X-A PIC X VALUE "Z".
             10 X-B PIC X VALUES ARE "Q" FROM (1) TO (4).
       01 I-GRP.
          05 I-TAB OCCURS DYNAMIC CAPACITY IN I-CAP FROM 2 INITIALIZED.
             10 I-A PIC X(2).
             10 I-B PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" E-CAP "][" E-TAB(1) "|" E-TAB(3) "]"
           DISPLAY "2[" N-CAP "][" N-A(1) N-B(1) "|" N-A(2) N-B(2) "]"
           DISPLAY "3[" O-CAP "][" O-A(1) O-B(1) "|" O-A(2) O-B(2) "]"
           DISPLAY "4[" Z-CAP "]"
           SET Z-CAP TO 2
           DISPLAY "5[" Z-CAP "][" Z-TAB(1) "|" Z-TAB(2) "]"
           DISPLAY "6[" X-CAP "][" X-A(1) X-B(1) "|" X-A(4) X-B(4) "]"
           DISPLAY "7[" I-CAP "][" I-A(1) "/" I-B(1) "|"
                        I-A(2) "/" I-B(2) "]"
           GOBACK.
END PROGRAM PB500F1DYN.
