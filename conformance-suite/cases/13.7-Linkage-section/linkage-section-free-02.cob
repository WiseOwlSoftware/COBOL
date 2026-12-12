*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1249-linkage-condition-name-not-referenceable
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1249 -- ISO 13.7.3 SR4 e) (cite.py --check 13.7.3 "It is a condition-name or
      *> index-name associated with a data item that satisfies one of the above conditions"
      *> -> OK 13.7.3 4)). L-Z-ON is a condition-name of L-Z, and L-Z satisfies none of a)-d)
      *> (it is not a USING operand, nor under one, nor a redefinition, nor BASED), so the
      *> condition-name is not referenceable either: COBOL2746.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N2C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N2C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC 9(4).
           88  L-Z-ON VALUE 1.
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           IF L-Z-ON DISPLAY "ON".
           EXIT PROGRAM.
       END PROGRAM PB1249N2C.
       END PROGRAM PB1249N2.
*>--- test
*> id: pb1249-linkage-index-name-not-referenceable
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1249 -- ISO 13.7.3 SR4 e) (cite.py --check 13.7.3 "It is a condition-name or
      *> index-name associated with a data item that satisfies one of the above conditions"
      *> -> OK 13.7.3 4)). L-IX is the index-name of the table L-TE, which sits in the record
      *> L-T; L-T is not a USING operand, not a redefinition and not BASED, so neither the table
      *> nor its index-name is referenceable: COBOL2746 at SET L-IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N3C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N3C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-T.
           05  L-TE PIC X OCCURS 3 INDEXED BY L-IX.
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           SET L-IX TO 2.
           EXIT PROGRAM.
       END PROGRAM PB1249N3C.
       END PROGRAM PB1249N3.
*>--- test
*> id: pb1249-linkage-item-not-referenceable
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1249 -- ISO 13.7.3 SR4 (cite.py --check 13.7.3 "may be referenced within the
      *> procedure division of that source element if, and only if, it satisfies one of the
      *> following conditions" -> OK 13.7.3 4)). L-Z is a linkage record that is not an operand
      *> of the USING phrase, not subordinate to one, not a redefinition or renaming of one and
      *> not BASED, so MOVE 5 TO L-Z references an item the procedure division may not reference.
      *> The compiler used to give L-Z callee-local storage and run the program: COBOL2746.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N1C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           MOVE 5 TO L-Z.
           DISPLAY L-Z.
           EXIT PROGRAM.
       END PROGRAM PB1249N1C.
       END PROGRAM PB1249N1.
*>--- test
*> id: pb1249-linkage-redefines-of-non-formal
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1249 -- ISO 13.7.3 SR4 c) (cite.py --check 13.7.3 "It is defined with a REDEFINES
      *> or RENAMES clause, the object of which satisfies one of the above conditions" -> OK 13.7.3
      *> 4)). L-ZR REDEFINES L-Z, and the OBJECT L-Z satisfies none of a)-b) (it is not a USING
      *> operand, nor under one, nor BASED), so the redefinition is not referenceable:
      *> COBOL2746. The positive twin (L-A2 REDEFINES the USING operand L-A) is
      *> 85/pb1249_linkage_referenceable_legs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N4C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N4C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC X(4).
       01  L-ZR    REDEFINES L-Z PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           DISPLAY L-ZR.
           EXIT PROGRAM.
       END PROGRAM PB1249N4C.
       END PROGRAM PB1249N4.
*>--- test
*> id: pb1249_linkage_based_item_referenceable
*> rules: [SR-13.7.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.7.3 SR4, lead-in: "A based data item may be referenced as described in
      *>   13.18.5, BASED clause; otherwise, a data item defined in the linkage section ...
      *>   may be referenced ... if, and only if, ..." (cite.py --check 13.7.3
      *>   "A based data item may be referenced as described in 13.18.5" -> OK 13.7.3 4))
      *> L-B is a linkage item that is NOT a USING operand, NOT subordinate to one and NOT
      *>   a redefinition: only its BASED clause (introduced in 2002) makes it referenceable.
      *> DERIVATION: SET ADDRESS OF L-B TO ADDRESS OF G (8.6.5 -- cite.py --check 8.6.5 "An association is established linking the based entry to actual data" -> OK; 13.18.5.4 GR1) associates the
      *>   based entry with G's storage, so DISPLAY L-B shows G's eight characters => ABCDEFGH
      *>   and a MOVE through L-B changes G => ZZZZZZZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G       PIC X(8) VALUE "ABCDEFGH" GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249D".
           DISPLAY G.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249D.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-B     PIC X(8) BASED.
       PROCEDURE DIVISION.
       SUB-P.
           SET ADDRESS OF L-B TO ADDRESS OF G.
           DISPLAY L-B.
           MOVE "ZZZZZZZZ" TO L-B.
           GOBACK.
       END PROGRAM PB1249D.
       END PROGRAM PB1249C.
*>--- test
*> id: pb5876-linkage-odo-object-search
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB5876 -- ISO §2023:13.7.3 SR4: a linkage item "may be referenced within the procedure division of
      *> that source element if, and only if," it meets one of the rule's conditions; §2023:8.4.5: "An implicit
      *> reference in a procedure division statement occurs when the name of the data item is not written in that
      *> procedure division statement and it contributes to, or is affected by, the execution of the statement."
      *> The SEARCH of L-E ends at the table's current number of occurrences, the value of L-N, its OCCURS
      *> DEPENDING ON object, so the statement references L-N; L-N's record L-2 is no USING operand and not
      *> BASED, so the program is refused with COBOL2746. It used to compile and search no occurrence (L-N read
      *> from storage the caller never passed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1.
          05 W-E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO W-1
           CALL "PB5876N" USING W-1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-1.
          05 L-E PIC X OCCURS 1 TO 5 DEPENDING ON L-N INDEXED BY L-X.
       01 L-2.
          05 L-N PIC 9.
       PROCEDURE DIVISION USING L-1.
           SET L-X TO 1
           SEARCH L-E AT END DISPLAY "END"
               WHEN L-E (L-X) = "B" DISPLAY "B"
           END-SEARCH
           GOBACK.
       END PROGRAM PB5876N.
       END PROGRAM PB5876M.
*>--- test
*> id: pb5876-linkage-odo-object-table-all-argument
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB5876 (review finding R1-1, sibling) -- ISO §2023:13.7.3 SR4: a linkage item "may be referenced within the
      *> procedure division of that source element if, and only if," it meets one of the rule's conditions;
      *> §2023:8.4.5: "An implicit reference in a procedure division statement occurs when the name of the data
      *> item is not written in that procedure division statement and it contributes to, or is affected by, the
      *> execution of the statement." The argument L-E (ALL) stands for every current occurrence of the table
      *> (§2023:15.3), whose number is the value of L-N, its OCCURS DEPENDING ON object, so the statement references L-N;
      *> L-N's record L-2 is no USING operand and not BASED, so the program is refused with COBOL2746. It used to
      *> compile and fail at run time with EC-ARGUMENT-FUNCTION (L-N read from storage the caller never passed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876FM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1.
          05 W-E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           MOVE "EDCBA" TO W-1
           CALL "PB5876FN" USING W-1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-1.
          05 L-E PIC X OCCURS 1 TO 5 DEPENDING ON L-N.
       01 L-2.
          05 L-N PIC 9.
       PROCEDURE DIVISION USING L-1.
           DISPLAY FUNCTION MAX (L-E (ALL))
           GOBACK.
       END PROGRAM PB5876FN.
       END PROGRAM PB5876FM.
*>--- test
*> id: pb5876-linkage-odo-object-table-all-argument-using-operand
*> rules: [SR-13.7.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> The control of pb5876-linkage-odo-object-table-all-argument: L-2, the record of L-E's OCCURS DEPENDING ON
      *> object L-N, is an operand of the USING phrase, so ISO §2023:13.7.3 SR4 admits L-N and the argument reads it.
      *> L-E (ALL) is "as if each table element associated with that subscript position were specified" (§2023:15.3),
      *> the current occurrences of the table: the first 3 of "ABCDE". Their maximum is "C", never the "E" of the
      *> table's 5th character, which is no occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876GM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1.
          05 W-E PIC X OCCURS 5 TIMES.
       01 W-2.
          05 W-N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO W-1
           CALL "PB5876GN" USING W-1 W-2
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876GN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-1.
          05 L-E PIC X OCCURS 1 TO 5 DEPENDING ON L-N.
       01 L-2.
          05 L-N PIC 9.
       PROCEDURE DIVISION USING L-1 L-2.
           DISPLAY "MAX=" FUNCTION MAX (L-E (ALL))
           GOBACK.
       END PROGRAM PB5876GN.
       END PROGRAM PB5876GM.
*>--- test
*> id: pb5876-linkage-odo-object-table-sort
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB5876 (review finding R1-1) -- ISO §2023:13.7.3 SR4: a linkage item "may be referenced within the
      *> procedure division of that source element if, and only if," it meets one of the rule's conditions;
      *> §2023:8.4.5: "An implicit reference in a procedure division statement occurs when the name of the data
      *> item is not written in that procedure division statement and it contributes to, or is affected by, the
      *> execution of the statement." The Format-2 SORT of L-E sorts the table's current occurrences
      *> (§2023:14.9.40.4 GR20), the value of L-N, its OCCURS DEPENDING ON object, so the statement references L-N;
      *> L-N's record L-2 is no USING operand and not BASED, so the program is refused with COBOL2746. It used to
      *> compile and sort nothing (L-N read from storage the caller never passed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1.
          05 W-E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           MOVE "EDCBA" TO W-1
           CALL "PB5876SN" USING W-1
           DISPLAY "W-1=" W-1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876SN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-1.
          05 L-E PIC X OCCURS 1 TO 5 DEPENDING ON L-N.
       01 L-2.
          05 L-N PIC 9.
       PROCEDURE DIVISION USING L-1.
           SORT L-E ASCENDING
           GOBACK.
       END PROGRAM PB5876SN.
       END PROGRAM PB5876SM.
*>--- test
*> id: pb5876-linkage-odo-object-table-sort-using-operand
*> rules: [SR-13.7.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> The control of pb5876-linkage-odo-object-table-sort: L-2, the record of L-E's OCCURS DEPENDING ON object
      *> L-N, is an operand of the USING phrase, so ISO §2023:13.7.3 SR4 admits L-N and the SORT reads it. The SORT
      *> orders the table's current occurrences (§2023:14.9.40.4 GR20: "The number of occurrences of table elements
      *> referenced by data-name-2 is determined by the rules in the OCCURS clause"), the first 3 of "EDCBA", into
      *> ascending order, and leaves the 4th and 5th characters, which are no occurrence of the table, as they
      *> were: W-1 becomes "CDEBA".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876UM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1.
          05 W-E PIC X OCCURS 5 TIMES.
       01 W-2.
          05 W-N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           MOVE "EDCBA" TO W-1
           CALL "PB5876UN" USING W-1 W-2
           DISPLAY "W-1=" W-1
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876UN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-1.
          05 L-E PIC X OCCURS 1 TO 5 DEPENDING ON L-N.
       01 L-2.
          05 L-N PIC 9.
       PROCEDURE DIVISION USING L-1 L-2.
           SORT L-E ASCENDING
           GOBACK.
       END PROGRAM PB5876UN.
       END PROGRAM PB5876UM.
*>--- test
*> id: pb6303-linkage-odo-object-condition-name
*> rules: [SR-13.7.3-4]
*> portable: unverified
*>---
      *> kb/Work PB6303 -- ISO §2023:13.7.3 SR4: a linkage item "may be referenced within the procedure division of
      *> that source element if, and only if," it meets one of the rule's conditions; §2023:8.4.5: "An implicit
      *> reference in a procedure division statement occurs when the name of the data item is not written in that
      *> procedure division statement and it contributes to, or is affected by, the execution of the statement."
      *> The condition-name W-BLANK is tested by IF and set by SET ... TO TRUE; either way the statement evaluates its conditional
      *> variable W-REC, whose length is the value of L-N, the OCCURS DEPENDING ON object of W-T, so the statement references L-N.
      *> L-N's record L-REC is no USING operand (the procedure division has no USING phrase) and not BASED, so each statement is
      *> refused with COBOL2746. It used to compile clean and read the length of W-REC from storage the caller never passed.
      *> Why it can fail: the condition-name's place is built by an entry that skips the implicit LINKAGE screen, so the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6303A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-REC.
          88 W-BLANK VALUE SPACES.
          05 W-T PIC X OCCURS 1 TO 5 DEPENDING ON L-N.
       LINKAGE SECTION.
       01 L-REC.
          05 L-N PIC 9.
       PROCEDURE DIVISION.
           IF W-BLANK
               DISPLAY "BLANK"
           END-IF
           SET W-BLANK TO TRUE
           STOP RUN.
*>--- test
*> id: pb1250-function-formal-arithmetic-receiver
*> rules: [SR-13.7.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1250 -- ISO 13.7.3 SR5 (cite.py --check 13.7.3 "A formal parameter of a function
      *> shall not be used as a receiving operand" -> OK 13.7.3 5)). ADD 1 TO P-X stores into the
      *> function's formal parameter P-X: COBOL2747. P-R, the RETURNING item, is not a formal
      *> parameter and COMPUTE P-R is legal (positive twin: 2002/pb1250_function_formal_read_only).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1250N1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-X     PIC 9(4).
       01  P-R     PIC 9(5).
       PROCEDURE DIVISION USING P-X RETURNING P-R.
           ADD 1 TO P-X.
           COMPUTE P-R = P-X * 2.
           GOBACK.
       END FUNCTION PB1250N1.
