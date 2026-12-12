*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-fdt-arity-five-arguments
*> rules: [FMT-15.40.2]
*> portable: unverified
*>---
      *> ISO §2023:15.40.2's general format brackets exactly ONE trailing
      *> argument: FUNCTION FORMATTED-DATETIME ( argument-1 argument-2
      *> argument-3 [ argument-4 ] ). There is no argument-5, and no rule in
      *> §2023:15.40.3 names one, so a fifth argument is not a reference to this
      *> function at any arity. The upper end of the bracket matters as much
      *> as the lower: a catalog row reading 3..5 would pass every line of
      *> 2023/l1_fdt_general_format and its two-argument sibling negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTNEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               143951 45296 300 0) TO R
           STOP RUN.
*>--- test
*> id: l1-fdt-arity-two-arguments
*> rules: [FMT-15.40.2]
*> portable: unverified
*>---
      *> ISO §2023:15.40.2's general format is FUNCTION FORMATTED-DATETIME
      *> ( argument-1 argument-2 argument-3 [ argument-4 ] ): THREE arguments
      *> are required and only the fourth is bracketed. Two arguments is not
      *> a form the function has. The rules confirm it position by position -
      *> §2023:15.40.3 AR1 the format, r3 the date, r4 the time - and §2023:15.40.4 RV1
      *> makes the returned value a combination of BOTH values, so there is
      *> nothing for a two-argument reference to return.
      *> This is the reject side of 2023/l1_fdt_general_format, which pins
      *> the accepting arities: a catalog row reading 2..4 would satisfy
      *> every line of that golden and still be wrong here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTNEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 143951)
               TO R
           STOP RUN.
*>--- test
*> id: l1_fdt_general_format
*> rules: [FMT-15.40.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.2 general format - FUNCTION FORMATTED-DATETIME
      *> ( argument-1 argument-2 argument-3 [ argument-4 ] ): the two
      *> required words, the required argument TRIO, and the ONE optional
      *> trailing argument. Both words are UNDERLINED in the printed format,
      *> so both are required; §2023:8.4.3.2.3 SR2 is the sole licence to omit the
      *> first - "If intrinsic-function-name-1 or the ALL phrase is specified
      *> in the REPOSITORY paragraph ... the word FUNCTION may be omitted
      *> from the function-identifier; otherwise the word FUNCTION is
      *> required" - and the REPOSITORY paragraph below supplies it.
      *>
      *> THE ARITY IS THE HALF A POSITIVE GOLDEN CANNOT PROVE ALONE: a
      *> catalog row reading 2..4 or 3..5 would pass every line here. The
      *> reject side is the negative corpus - l1-fdt-arity-two-arguments and
      *> l1-fdt-arity-five-arguments (COBOL1504); the un-licensed omission
      *> of FUNCTION is the generic §2023:8.4.3.2.3 SR2 arm, pinned by
      *> negative/kof-undeclared-intrinsic-args (COBOL1543).
      *>
      *> Every expected value is derived from the rule text, not observed:
      *>   §2023:15.5.2 - integer date 1 is 1601-01-01, so 143951 is 1995-02-15
      *>             (143950 days after 1601-01-01).
      *>   §2023:15.5.5 - a standard numeric time form value is seconds past
      *>             midnight, so 45296 = 12*3600 + 34*60 + 56 is 12:34:56.
      *>   §2023:15.3.3.7 - a basic combined format is a basic date format, an
      *>             uppercase T, and a basic time format; the T appears in
      *>             the data.
      *>   §2023:15.40.4 RV3 - for an OFFSET format argument-3 is reflected
      *>             DIRECTLY in the time portion and argument-4 DIRECTLY in
      *>             the offset portion: +300 minutes is 5h00m, so +0500.
      *>   §2023:15.40.3 AR7 - argument-4 omitted for an offset format evaluates as
      *>             though 0 were specified, and §2023:15.3.3.6.1 requires a plus
      *>             sign when both offset subfields are zero: +0000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FORMATTED-DATETIME INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       01 D PIC 9(7) VALUE 143951.
       01 S PIC 9(5) VALUE 45296.
       PROCEDURE DIVISION.
       MAIN.
      *> The THREE-argument form: the bracketed argument-4 omitted.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D S) TO R
           DISPLAY "A3-LOCAL=" R
      *> The FOUR-argument form: the bracketed argument-4 written.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 300) TO R
           DISPLAY "A4-OFFSET=" R
      *> The SAME format with the bracket EMPTY - the optional argument is
      *> the only difference between this reference and the one above.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S) TO R
           DISPLAY "A3-OFFSET=" R
      *> §2023:8.4.3.2.3 SR2 - under the REPOSITORY declaration the word FUNCTION
      *> may be omitted; the reference is the SAME function-identifier and
      *> must give the same value at both arities.
           MOVE FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 300) TO R
           DISPLAY "KOF-A4=" R
           MOVE FORMATTED-DATETIME("YYYYMMDDThhmmss" D S) TO R
           DISPLAY "KOF-A3=" R
           GOBACK.
END PROGRAM L1FDT01.
