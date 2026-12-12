      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5985-object-computer-reserved-word-name
      *> rules: [FMT-12.3.6.2, 1985-SR-VI.4.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5985 - a reserved word written where OBJECT-COMPUTER's computer-name-1
      *> stands is no system-name (§1985:VI.4.4.3 SR1 "Computer-name is a system-name.";
      *> §1985:III.2: a reserved word "must not appear in the program as user-defined words or
      *> system-names"; §2023:8.3.2.1 SR1). It used to draw the parse layer's COBOL1970 "not a
      *> clause of the OBJECT-COMPUTER paragraph"; it is now COBOL7654, as a literal there is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5985OC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: l1c19_native_collating_default
      *> rules: [GR-12.3.6.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.6.4 GR10 — no PCS anywhere: the NATIVE collating
      *>   sequences
      *> "When the PROGRAM COLLATING SEQUENCE clause is not specified
      *>   and the
      *> source unit is not contained within a source unit for which a
      *>   PROGRAM
      *> COLLATING SEQUENCE clause is specified, the initial program
      *>   collating
      *> sequences are the native alphanumeric collating sequence and
      *>   the native
      *> national collating sequence."
      *> OK  §2023:12.3.6.4 GR10  (General rules)
      *> Documented native sequences (docs/CONFORMANCE.md DOC-A.1-8):
      *>   the
      *> ordinal of a native character is its UTF-16 code unit plus one,
      *>   in
      *> BOTH native sets, and the native order is code-unit order.
      *> L1C19P (outer, no PCS) contains L1C19Q (no PCS): both arms of
      *>   the
      *> rule's condition hold for both. L1C19R, a separate program of
      *>   the same
      *> compilation group, DOES declare PCS (an EBCDIC alphabet) and is
      *>   never
      *> called - it must not reach L1C19P/L1C19Q.
      *> Derivation (native = code-unit order):
      *>  "a"(X61) > "B"(X42) TRUE; "0"(X30) < "A"(X41) TRUE (in EBCDIC
      *>    both
      *>  would be FALSE); N"a" > N"B" TRUE (native national, same
      *>    order);
      *>  ORD("A") = X41+1 = 66; ORD("a") = 98; MAX("a" "B") = a.
      *>  The contained program prints the same, prefixed IN-.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5).
       01 O PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "OUT-" TO R
           PERFORM SHOW-ORDER
           CALL "L1C19Q"
           GOBACK.
       SHOW-ORDER.
           IF "a" > "B" DISPLAY R "A1=T" ELSE DISPLAY R "A1=F" END-IF
           IF "0" < "A" DISPLAY R "A2=T" ELSE DISPLAY R "A2=F" END-IF
           IF N"a" > N"B" DISPLAY R "N1=T" ELSE DISPLAY R "N1=F" END-IF
           MOVE FUNCTION ORD("A") TO O
           DISPLAY R "ORD-A=" O
           MOVE FUNCTION ORD("a") TO O
           DISPLAY R "ORD-a=" O
           DISPLAY R "MAX=" FUNCTION MAX("a" "B").

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5).
       01 O PIC 9(3).
       PROCEDURE DIVISION.
           MOVE "IN-" TO R
           IF "a" > "B" DISPLAY R "A1=T" ELSE DISPLAY R "A1=F" END-IF
           IF "0" < "A" DISPLAY R "A2=T" ELSE DISPLAY R "A2=F" END-IF
           IF N"a" > N"B" DISPLAY R "N1=T" ELSE DISPLAY R "N1=F" END-IF
           MOVE FUNCTION ORD("A") TO O
           DISPLAY R "ORD-A=" O
           MOVE FUNCTION ORD("a") TO O
           DISPLAY R "ORD-a=" O
           DISPLAY R "MAX=" FUNCTION MAX("a" "B")
           GOBACK.
       END PROGRAM L1C19Q.
       END PROGRAM L1C19P.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS EB.
       SPECIAL-NAMES.
           ALPHABET EB IS EBCDIC.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM L1C19R.
      *>--- test
      *> id: pb1082_pcs_forward_alphabet
      *> rules: [SR-12.3.6.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB1082 - ISO 12.3.6.3 SR1: "Alphabet-name-1 shall reference an alphabet that defines an alphanumeric
      *> collating sequence" (cite.py --check 12.3.6.3 "Alphabet-name-1 shall reference an alphabet that defines an
      *> alphanumeric collating sequence"). This is the positive side (the refusals are the negative corpus, pb1082-*):
      *> the OBJECT-COMPUTER paragraph PRECEDES SPECIAL-NAMES in source, so REV is a FORWARD reference - the screen must
      *> look for the alphabet after the SPECIAL-NAMES paragraph has bound, not at the clause.
      *> REV IS "Z" THRU "A" gives Z the first position and A the twenty-sixth (12.3.7.4 GR7 k5: a THROUGH run is
      *> assigned successive ascending positions, in either direction), so under the program collating sequence "A"
      *> is NOT less than "B" (A is at position 26, B at 25) - the native order would say it is.
      *>   REV-GT - "A" > "B" under REV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1082POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. ANY-COMPUTER PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CA PIC X VALUE "A".
       01  CB PIC X VALUE "B".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           IF CA > CB DISPLAY "REV-GT" ELSE DISPLAY "REV-LE" END-IF
           EXIT PROGRAM.
       END PROGRAM PB1082POS.
