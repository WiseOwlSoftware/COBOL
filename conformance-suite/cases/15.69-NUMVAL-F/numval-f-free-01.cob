*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-numvalf-arity
*> rules: [FMT-15.69.2]
*> portable: unverified
*>---
      *> ISO §2023:15.69.2 general format — "FUNCTION NUMVAL-F ( argument-1 )". Both FUNCTION and NUMVAL-F are
      *> underlined (required words) and the format has exactly ONE argument position: no repetition brace,
      *> no bracketed second position, no keyword phrase. §2023:15.3 opens with "The definition of a function
      *> specifies the number of arguments required, which may be zero, one, or more", and §2023:15.69.2 is that
      *> definition — so a two-argument reference is not a NUMVAL-F reference at all. COBOL1504.
      *>
      *> The ADMIT side — the one-argument reference written exactly as §2023:15.69.2 prints it, with values
      *> derived from §2023:15.69.3 AR1/r4 and §2023:15.69.4 RV1 — is
      *> conformance:cases/15.69.3-Argument-rules/numvalf_decimal_comma_and_spaces. The pair is what pins the format: that one shows
      *> the printed shape is accepted and evaluated, this one shows the arity in the format is a bound and
      *> not decoration.
      *>
      *> reject-at omits 85: NUMVAL-F was introduced by ISO/IEC 1989:2002, so below 2002 the reference draws
      *> the introduction gate instead — a different rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NVFARITY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(8) VALUE "1.5E+1".
       01 S2 PIC X(8) VALUE "2.5E+2".
       01 R  PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION NUMVAL-F(S1 S2) TO R.
           DISPLAY R.
           STOP RUN.
       END PROGRAM L1NVFARITY.
*>--- test
*> id: l1-numvalf-arity-zero
*> rules: [FMT-15.69.2]
*> portable: unverified
*>---
      *> ISO §2023:15.69.2 general format — "FUNCTION NUMVAL-F ( argument-1 )". This is the DEFICIT direction
      *> of the same single argument position that conformance:cases/15.69-NUMVAL-F/l1-numvalf-arity pins in the
      *> excess direction. The figure prints exactly ONE argument position: no repetition brace, no
      *> bracketed second position, and nothing making the one position optional. §2023:15.3 opens "The
      *> definition of a function specifies the number of arguments required, which may be zero, one, or
      *> more" — and §2023:15.69.2 IS that definition — so the count in the figure is a bound in BOTH
      *> directions, and a reference supplying none is not a NUMVAL-F reference. COBOL1504
      *> ("FUNCTION NUMVAL-F takes 1 argument(s); 0 given (ISO §2023:15.3)").
      *>
      *> ⚠ ITS OWN FILE, DELIBERATELY. An empty argument list is the one arity shape that could in
      *> principle be refused by the PARSER rather than by the arity check; kept apart from
      *> l1-numvalf-arity so that a parse abort here can never mask the excess-direction fixture's
      *> diagnostic, and so each direction fails or passes on its own evidence.
      *>
      *> The ADMIT side of the format — the one-argument reference written exactly as §2023:15.69.2 prints
      *> it — is conformance:cases/15.69.3-Argument-rules/numvalf_decimal_comma_and_spaces.
      *>
      *> reject-at omits 85: NUMVAL-F was introduced by ISO/IEC 1989:2002, so below 2002 the reference
      *> draws the introduction gate instead — a different rule, and matching the .err there would be a
      *> false green.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NVFARIT0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION NUMVAL-F ( ) TO R.
           DISPLAY R.
           STOP RUN.
       END PROGRAM L1NVFARIT0.
*>--- test
*> id: pb3839_numval_f_below_2002
*> rules: [RV-15.69.4-2]
*> portable: unverified
*>---
      *> PB3839 - the negative twin of pb3839_numval_f_one_value. FUNCTION NUMVAL-F is a COBOL-2002 introduction (the
      *> catalog's edition window, the R28 research recorded beside the NUMVAL-F row), so below 2002 the D8 catalog
      *> window rejects the reference BY NAME - COBOL1502 - and no returned-value rule of 15.69.4 applies to the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3839NVF85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R4 PIC S9V9(4).
       PROCEDURE DIVISION.
           COMPUTE R4 ROUNDED = FUNCTION NUMVAL-F("0.12340000000001").
           STOP RUN.
       END PROGRAM PB3839NVF85.
