      *>--- conformance-case
      *> id: l1c19_native_collating_default
      *> rules: [GR-12.3.6.4-10, 2014-GR-12.3.5.3-10, 2014-RV-15.65.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: with no PROGRAM COLLATING SEQUENCE the order is the native one, "An
      *>   implementor-defined collating sequence" (§2002:4 definition 4.133), so every
      *>   comparison result and ORD value below is the implementor's.
      *> §2002:12.2.5.3 GR10 - no PCS anywhere: the native collating
      *>   sequences.
      *> "When the PROGRAM COLLATING SEQUENCE clause is not specified and
      *>   the source unit is not contained within a source unit for
      *>   which a PROGRAM COLLATING SEQUENCE clause is specified, the
      *>   initial program collating sequences are the native
      *>   alphanumeric collating sequence and the native national
      *>   collating sequence."
      *> Documented native sequences (docs/CONFORMANCE.md DOC-A.1-8):
      *>   the ordinal of a native character is its UTF-16 code unit
      *>   plus one, in BOTH native sets, and the native order is
      *>   code-unit order.
      *> L1C19P (outer, no PCS) contains L1C19Q (no PCS): both arms of
      *>   the rule's condition hold for both. L1C19R, a separate
      *>   program of the same compilation group, DOES declare a PCS (a
      *>   literal alphabet that puts "a" and "A" before "0" and "B")
      *>   and is never called - it must not reach L1C19P/L1C19Q.
      *> The comparisons are between data items: "A relation condition
      *>   shall contain at least one reference to an operand that is
      *>   not a literal" (§2002:8.8.4.1.1).
      *> Derivation (native = code-unit order):
      *>  "a"(X61) > "B"(X42) TRUE; "0"(X30) < "A"(X41) TRUE (under
      *>    L1C19R's alphabet both would be FALSE); N"a" > N"B" TRUE
      *>    (native national, same order);
      *>  ORD("A") = X41+1 = 66; ORD("a") = 98; MAX("a" "B") = a.
      *>  The contained program prints the same, prefixed IN-.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(5).
       01 O  PIC 9(3).
       01 XA PIC X VALUE "a".
       01 XB PIC X VALUE "B".
       01 X0 PIC X VALUE "0".
       01 XU PIC X VALUE "A".
       01 NA PIC N VALUE N"a".
       01 NB PIC N VALUE N"B".
       01  O-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "OUT-" TO R
           PERFORM SHOW-ORDER
           CALL "L1C19Q"
           STOP RUN.
       SHOW-ORDER.
           IF XA > XB DISPLAY R "A1=T" ELSE DISPLAY R "A1=F" END-IF
           IF X0 < XU DISPLAY R "A2=T" ELSE DISPLAY R "A2=F" END-IF
           IF NA > NB DISPLAY R "N1=T" ELSE DISPLAY R "N1=F" END-IF
           MOVE FUNCTION ORD("A") TO O
           MOVE O TO O-E
           DISPLAY R "ORD-A=" O-E
           MOVE FUNCTION ORD("a") TO O
           MOVE O TO O-E
           DISPLAY R "ORD-a=" O-E
           DISPLAY R "MAX=" FUNCTION MAX("a" "B").

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(5).
       01 O  PIC 9(3).
       01 XA PIC X VALUE "a".
       01 XB PIC X VALUE "B".
       01 X0 PIC X VALUE "0".
       01 XU PIC X VALUE "A".
       01 NA PIC N VALUE N"a".
       01 NB PIC N VALUE N"B".
       01  O-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "IN-" TO R
           IF XA > XB DISPLAY R "A1=T" ELSE DISPLAY R "A1=F" END-IF
           IF X0 < XU DISPLAY R "A2=T" ELSE DISPLAY R "A2=F" END-IF
           IF NA > NB DISPLAY R "N1=T" ELSE DISPLAY R "N1=F" END-IF
           MOVE FUNCTION ORD("A") TO O
           MOVE O TO O-E
           DISPLAY R "ORD-A=" O-E
           MOVE FUNCTION ORD("a") TO O
           MOVE O TO O-E
           DISPLAY R "ORD-a=" O-E
           DISPLAY R "MAX=" FUNCTION MAX("a" "B")
           GOBACK.
       END PROGRAM L1C19Q.
       END PROGRAM L1C19P.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS EB.
       SPECIAL-NAMES.
           ALPHABET EB IS "a" "A" "0" "B".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM L1C19R.
