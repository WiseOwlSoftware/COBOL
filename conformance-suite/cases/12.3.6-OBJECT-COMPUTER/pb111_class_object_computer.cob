*>--- conformance-case
*> id: pb111_class_object_computer
*> rules: [GR-12.3.6.4-8, GR-12.3.6.4-11, GR-14.6.6-2, SR-8.10-T1.19,
*>    2014-GR-12.3.3-1, 2014-GR-12.3.5.3-1, 2014-GR-14.6.6-2,
*>    2014-GR-14.6.2.1.1-p5, 2014-SR-8.10-T1.13]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the CLS-UP line rests on the locale "tr-TR", whose allowable names and content the implementor specifies
*>   (§2002:12.2.6.3 GR5), and on that locale's LC_CTYPE (§2002:12.2.5.3 GR8).
      *> A CLASS-ID's OBJECT-COMPUTER paragraph - its PROGRAM COLLATING SEQUENCE and CHARACTER CLASSIFICATION clauses -
      *> applies to the methods of the class: "All clauses of the OBJECT-COMPUTER paragraph apply to the source unit in
      *> which they are explicitly or implicitly specified and to any source unit contained within that source unit"
      *> (§2002:12.2.5.3 GR1). Each relation compares a data item with a literal, since "A relation condition shall
      *> contain at least one reference to an operand that is not a literal" (§2002:8.8.4.1.1).
      *>
      *> What each line proves:
      *>   CLS-UP  - a factory method of a class with CHARACTER CLASSIFICATION IS TR: UPPER-CASE("i") gives U+0130
      *>             (ORD 305) under the Turkish LC_CTYPE (§2002:12.2.5.3 GR8), witnessed by FUNCTION ORD.
      *>   CLS-REL - an object method of a class with PROGRAM COLLATING SEQUENCE IS REV ("Z" THRU "A"): W-A < "B", W-A
      *>             holding "A", is FALSE under REV, the sequence that determines "the truth value of any alphanumeric
      *>             comparisons" in the method (§2002:12.2.5.3 GR11) -> "GT".
      *>   PRG-REL - the invoking program has no collating sequence, so its sequence is the native one (§2002:12.2.5.3
      *>             GR10) and the same relation is TRUE -> "LT".
      *> Every DISPLAY is of an alphanumeric or unsigned integer DISPLAY item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB111MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB111CLS
           CLASS PB111REV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       01  O               USAGE OBJECT REFERENCE PB111REV.
       01  W-A             PIC X VALUE "A".
       01  N-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           INVOKE PB111CLS "UPM" RETURNING S
           MOVE FUNCTION ORD(S(1:1)) TO N
           MOVE N TO N-E
           DISPLAY "CLS-UP=" N-E
           INVOKE PB111REV "NEW" RETURNING O
           INVOKE O "RELM" RETURNING S
           DISPLAY "CLS-REL=" S
           IF W-A < "B" MOVE "LT" TO S ELSE MOVE "GT" TO S END-IF
           DISPLAY "PRG-REL=" S
           STOP RUN.
       END PROGRAM PB111MAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB111CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. UPM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R               PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE("i") TO R.
       END METHOD UPM.
       END FACTORY.
       END CLASS PB111CLS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB111REV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RELM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W-A             PIC X VALUE "A".
       LINKAGE SECTION.
       01  R               PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           IF W-A < "B" MOVE "LT" TO R ELSE MOVE "GT" TO R END-IF.
       END METHOD RELM.
       END OBJECT.
       END CLASS PB111REV.
