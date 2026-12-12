*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb212-set-index-data-from-literal
*> rules: [SR-14.9.39.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR3: "If identifier-1 references a data item of class
      *> index, arithmetic-expression-1 shall not be specified."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 IXD USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IXD TO 3.
           SET IX TO IXD.
           DISPLAY K (IX).
           STOP RUN.
*>--- test
*> id: pb458-set-capacity-literal-below-minimum
*> rules: [SR-14.9.39.3-30]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR30 - "Integer-1 shall be nonnegative and, if TO is specified, integer-1 shall be not
      *> less than the minimum capacity defined in the corresponding OCCURS clause and not greater than the
      *> expected capacity, if specified." 13.18.38.4 GR16 names the minimum capacity ("Integer-4 is the minimum
      *> capacity of the table") and GR17 the expected capacity ("Integer-5 is the expected capacity"), so all
      *> three of SR30's bounds are decidable at compile time from FROM 2 TO 10.
      *> This is a SYNTAX rule over Format 14's LITERAL alternative, so a violation is a refusal. 14.9.39.4
      *> GR29/GR30's run-time condition and minimum-capacity clamp are the rules for arithmetic-expression-4 and
      *> are untouched.
      *> ⛔ The clamp used to stand in for the screen: SET WS-CAP TO 1 compiled, ran, and answered a capacity of
      *> 2 - a DIFFERENT value from the one written, for a program the standard requires the compiler to reject.
      *> kb/Work PB458.
      *> Rejected from 2014: OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR30 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-CAP TO 1
           DISPLAY WS-CAP
           STOP RUN.
*>--- test
*> id: pb452-set-content-numeric-edited
*> rules: [SR-14.9.39.3-31, GR-14.9.39.4-32, GR-14.9.39.4-36]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.3 SR31: "If FARTHEST-FROM-ZERO or NEAREST-TO-ZERO is specified, identifier-14
      *> shall reference a numeric data item." 8.5.2.12 lists what a NUMERIC data item is and 8.5.2.13 gives a
      *> numeric-EDITED item its own separate category, so an edited receiver is not admitted - and this is
      *> exactly where SET format 15 is NARROWER than the HIGHEST-ALGEBRAIC / LOWEST-ALGEBRAIC functions Annex
      *> D.32 offers as its alternatives, whose 15.43.3 / 15.58.3 rule 1 admits "category numeric or
      *> numeric-edited". Reading the rules as interchangeable would silently accept this. COBOL1938
      *> (kb/Work PB452).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452NUMERICEDITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EDITED PIC ZZ,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-EDITED TO FARTHEST-FROM-ZERO
           STOP RUN.
*>--- test
*> id: pb452_set_content_numeric
*> rules: [SR-14.9.39.3-31, GR-14.9.39.4-32, GR-14.9.39.4-36]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.2 Format 15 (numeric-content), general rules 32 and 36 - the SET statement that
      *> sets a numeric item to an extreme of its OWN data description. kb/Work PB452.
      *>
      *> GR32 a) "the content is set to the value farthest away from zero permitted by the specifications of
      *> identifier-14"; GR36 a) "the content is set to the nonzero value nearest to zero permitted by the
      *> specifications of identifier-14"; GR32 c) / GR36 c) "If the SIGN phrase is specified, the sign of the
      *> content of identifier-14 is set according to the SIGN specification; otherwise, the sign ... is set to
      *> indicate that the content is positive."
      *>
      *> Every expected value below is COMPUTED FROM THE DESCRIPTION, not from a run:
      *>   S9(4)V99  - a DigitCount item, 6 digit positions with scale 2, so the permitted magnitudes run
      *>               0.00 .. 9999.99 in steps of 0.01: farthest = 9999.99, nearest nonzero = 0.01.
      *>   9(4)V99   - the same digits, unsigned, so it holds no sign to set (GR32 c has nothing to apply).
      *>   S9(4) COMP-5 - a BinaryCapacity item (CONFORMANCE.md DOC-A.1-208): the item owns its 2-byte container's whole
      *>               two's-complement range -32768 .. 32767, so the two farthest-from-zero values differ in
      *>               MAGNITUDE and 14.9.39.3 SR31 a) makes the SIGN phrase mandatory (see the negative case
      *>               negative/pb452-set-content-sign-required).
      *>   S9(3)     - 3 digit positions, scale 0: farthest = 999, nearest nonzero = 1.
      *> Annex D.32 states the same values from the other side: SET CONTENT OF n TO FARTHEST-FROM-ZERO "is the
      *> same as ... MOVE HIGHEST-ALGEBRAIC (numeric-item) TO numeric-item", and with SIGN NEGATIVE, LOWEST-
      *> ALGEBRAIC; SET ... TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE, SMALLEST-ALGEBRAIC. Lines M1/M2/M3 assert
      *> that equivalence in the program itself, so the two surfaces cannot drift apart silently.
      *>
      *> The receivers carry SIGN IS LEADING SEPARATE so the printed sign is 13.18.52.4 GR6 b)'s '+'/'-' with no
      *> implementor latitude at all - this golden then does not depend on the --sign-encoding option's default.
      *> OF is written on some statements and omitted on others: 14.9.39.2 Format 15 underlines SET, CONTENT and
      *> TO and leaves OF bare, so it is an optional word (5.2.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SETCONTENTNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SIGNED   PIC S9(4)V99 SIGN IS LEADING SEPARATE.
       01 WS-UNSIGNED PIC 9(4)V99.
       01 WS-SMALL    PIC S9(3)    SIGN IS LEADING SEPARATE.
       01 WS-BINARY   PIC S9(4) COMP-5.
       01 WS-SHOW     PIC S9(9)    SIGN IS LEADING SEPARATE.
       01 WS-FOLD     PIC S9(4)V99 SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> GR32 a) + GR32 c) with no SIGN phrase - the positive extreme.
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO
           DISPLAY "A:" WS-SIGNED
      *> GR32 c) with SIGN NEGATIVE - the same magnitude, negative.
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           DISPLAY "B:" WS-SIGNED
      *> GR32 c) with SIGN POSITIVE written out - identical to A.
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO SIGN POSITIVE
           DISPLAY "C:" WS-SIGNED
      *> GR36 a) + c) - the nonzero value nearest to zero, 10 to the minus scale.
           SET CONTENT OF WS-SIGNED TO NEAREST-TO-ZERO
           DISPLAY "D:" WS-SIGNED
           SET CONTENT OF WS-SIGNED TO NEAREST-TO-ZERO SIGN NEGATIVE
           DISPLAY "E:" WS-SIGNED
      *> An UNSIGNED receiver: GR32 a) still names its farthest-from-zero value.
           SET CONTENT OF WS-UNSIGNED TO FARTHEST-FROM-ZERO
           DISPLAY "F:" WS-UNSIGNED
           SET CONTENT OF WS-UNSIGNED TO NEAREST-TO-ZERO
           DISPLAY "G:" WS-UNSIGNED
      *> OF OMITTED (5.2.3 - the word is not underlined in the printed general format).
           SET CONTENT WS-SMALL TO FARTHEST-FROM-ZERO
           DISPLAY "H:" WS-SMALL
           SET CONTENT WS-SMALL TO NEAREST-TO-ZERO SIGN NEGATIVE
           DISPLAY "I:" WS-SMALL
      *> SEVERAL RECEIVERS in one statement - the ellipsis on { identifier-14 }. Each receives the extreme of
      *> ITS OWN description (GR32 says "the content of identifier-14", per occurrence), so these two differ.
           SET CONTENT OF WS-SIGNED WS-SMALL TO FARTHEST-FROM-ZERO
           DISPLAY "J:" WS-SIGNED "/" WS-SMALL
      *> A two's-complement container reaches one further down than up (CONFORMANCE.md DOC-A.1-208), which is why SR31 a)
      *> demands the SIGN phrase here. Shown through a wide separate-sign item so the printed value is the whole
      *> magnitude and not the 4 digit positions the receiver's own PICTURE would display.
           SET CONTENT OF WS-BINARY TO FARTHEST-FROM-ZERO SIGN POSITIVE
           MOVE WS-BINARY TO WS-SHOW
           DISPLAY "K:" WS-SHOW
           SET CONTENT OF WS-BINARY TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           MOVE WS-BINARY TO WS-SHOW
           DISPLAY "L:" WS-SHOW
      *> IN-ARITHMETIC-RANGE (GR32 b / GR36 b): the content is set to whichever of the item's own extreme and
      *> the arithmetic mode's is closer to zero (farthest) or farther from zero (nearest). Under the default
      *> NATIVE mode the intermediate is binary64 - +-1.797E+308 down to 4.94E-324 - so a 6-digit fixed-point
      *> item's own bounds are the closer/farther ones and the phrase changes nothing here.
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO IN-ARITHMETIC-RANGE
           DISPLAY "M:" WS-SIGNED
           SET CONTENT OF WS-SIGNED TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE SIGN NEGATIVE
           DISPLAY "N:" WS-SIGNED
      *> THE ANNEX D.32 EQUIVALENCE, asserted rather than trusted.
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO
           MOVE FUNCTION HIGHEST-ALGEBRAIC(WS-FOLD) TO WS-FOLD
           IF WS-SIGNED = WS-FOLD
               DISPLAY "M1:SAME"
           ELSE
               DISPLAY "M1:DIFF"
           END-IF
           SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           MOVE FUNCTION LOWEST-ALGEBRAIC(WS-FOLD) TO WS-FOLD
           IF WS-SIGNED = WS-FOLD
               DISPLAY "M2:SAME"
           ELSE
               DISPLAY "M2:DIFF"
           END-IF
      *> (D.32's third equivalence, SET ... TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE against MOVE
      *> SMALLEST-ALGEBRAIC, is asserted in 2023/pb452_set_content_smallest_2023: the SMALLEST-ALGEBRAIC
      *> function is a COBOL-2023 addition while SET format 15 is a 2014 one, so it cannot be written here.)
           GOBACK.
END PROGRAM PB452SETCONTENTNUM.
*>--- test
*> id: pb452-set-content-not-standard-float
*> rules: [SR-14.9.39.3-32, GR-14.9.39.4-33]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.3 SR32: "If FLOAT-INFINITY, FLOAT-NOT-A-NUMBER, or FLOAT-NOT-A-NUMBER-SIGNALING
      *> is specified, identifier-14 shall reference a data item described with a standard floating-point usage."
      *> "Standard floating-point usage" is a DEFINED TERM and does not mean "any floating-point item": 3.166
      *> names float-binary-32/-64/-128 and 3.167 float-decimal-16/-34, while 21.x separately calls FLOAT-SHORT,
      *> FLOAT-LONG and FLOAT-EXTENDED floating-point numeric data items WITHOUT making them standard ones. Only
      *> a standard usage pins an ISO/IEC 60559:2020 BASIC INTERCHANGE FORMAT, which is what GR33-GR35's
      *> "canonical representation ... for the basic interchange format corresponding to the usage of
      *> identifier-14" has to be taken from; FLOAT-LONG's representation is implementor-defined (13.18.60.4
      *> GR13). COBOL1940 (kb/Work PB452). Declaring the same item FLOAT-BINARY-64 makes the statement legal -
      *> see 2014/pb452_set_content_float.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452NOTSTANDARDFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LONG USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-LONG TO FLOAT-INFINITY
           STOP RUN.
*>--- test
*> id: pb452_set_content_float
*> rules: [SR-14.9.39.3-32, GR-14.9.39.4-33, GR-14.9.39.4-34, GR-14.9.39.4-35, DOC-A.1-176]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.39.2 Format 15 (numeric-content), general rules 33, 34 and 35 - the three non-finite
      *> values SET CONTENT stores into a STANDARD floating-point item. kb/Work PB452.
      *>
      *> GR33 "If FLOAT-INFINITY is specified, the content of identifier-14 is set to a canonical representation
      *> of infinity as described in ISO/IEC 60559:2020, Clause 3, for the basic interchange format
      *> corresponding to the usage of identifier-14. If the SIGN phrase is specified, the sign of the content is
      *> set according to the SIGN specification, otherwise the sign is positive." GR34 and GR35 say the same of
      *> a quiet and of a signaling NaN, each "with the payload set to an implementor-defined value" - the
      *> Annex A.1 item 176 obligation, discharged in docs/CONFORMANCE.md 7 under DOC-A.1-176.
      *>
      *> 14.9.39.3 SR32 confines identifier-14 to a STANDARD floating-point usage (3.166 float-binary-32/-64/-128,
      *> 3.167 float-decimal-16/-34); FLOAT-LONG and COMP-2 are floating-point but NOT standard floating-point and
      *> are refused (negative/pb452-set-content-not-standard-float). FLOAT-BINARY-32 and FLOAT-BINARY-64 are the
      *> two this implementation provides - binary32 and binary64 exactly.
      *>
      *> WHAT IS OBSERVED, AND WHY THESE OBSERVATIONS. A conforming program cannot DISPLAY a non-finite value
      *> (14.6 EC-DATA-NOT-FINITE), so each line asserts a RELATION, which 21.x/8.8.4.2 evaluate for a standard
      *> floating-point operand consistently with ISO/IEC 60559:
      *>   1  two receivers of ONE statement both hold +infinity, and +infinity equals +infinity.
      *>   2  GR33's sign: -infinity is less than +infinity, so SIGN NEGATIVE reached the sign bit.
      *>   3  GR34: a quiet NaN is unequal to ITSELF - the defining observable property of a NaN, and proof the
      *>      receiver did not merely take some finite value.
      *>   4  GR35: a signaling NaN is likewise unequal to itself.
      *>   5  a NaN is not an infinity: the binary32 NaN and the binary32 +infinity are unequal.
      *> The QUIET-versus-SIGNALING distinction has no COBOL surface here - the class condition that would expose
      *> it (8.8.4.4's FLOAT-NOT-A-NUMBER-QUIET / -SIGNALING, kb/Work PB225) is not implemented - so it is pinned
      *> bit-for-bit by unit:IeeeSpecialsTests instead, against the same table this emitter writes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SETCONTENTFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P64 USAGE FLOAT-BINARY-64.
       01 WS-Q64 USAGE FLOAT-BINARY-64.
       01 WS-N64 USAGE FLOAT-BINARY-64.
       01 WS-M64 USAGE FLOAT-BINARY-64.
       01 WS-S32 USAGE FLOAT-BINARY-32.
       01 WS-I32 USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-P64 WS-Q64 TO FLOAT-INFINITY
           IF WS-P64 = WS-Q64
               DISPLAY "1:EQ"
           ELSE
               DISPLAY "1:NE"
           END-IF
           SET CONTENT OF WS-N64 TO FLOAT-INFINITY SIGN NEGATIVE
           IF WS-N64 < WS-P64
               DISPLAY "2:LT"
           ELSE
               DISPLAY "2:GE"
           END-IF
           SET CONTENT OF WS-M64 TO FLOAT-NOT-A-NUMBER
           IF WS-M64 = WS-M64
               DISPLAY "3:EQ"
           ELSE
               DISPLAY "3:NE"
           END-IF
           SET CONTENT WS-S32 TO FLOAT-NOT-A-NUMBER-SIGNALING SIGN POSITIVE
           IF WS-S32 = WS-S32
               DISPLAY "4:EQ"
           ELSE
               DISPLAY "4:NE"
           END-IF
           SET CONTENT OF WS-I32 TO FLOAT-INFINITY
           IF WS-S32 = WS-I32
               DISPLAY "5:EQ"
           ELSE
               DISPLAY "5:NE"
           END-IF
           GOBACK.
END PROGRAM PB452SETCONTENTFLOAT.
*>--- test
*> id: pb458_set_size_qualified_bare
*> rules: [SR-14.9.39.3-33, GR-14.9.39.4-39]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 2023 14.9.39.2 Format 16 - SET [ SIZE OF ] data-name-3 TO { integer-2 | arithmetic-expression-5 }.
      *> SIZE OF is a BRACKET, so the two arms are ONE format with one set of rules, and 14.9.39.3 SR33 says only
      *> "Data-name-3 shall reference a dynamic-length elementary data item" - it places no restriction on how
      *> the reference is written. 8.4.2.2.3 rule 2: "A name may be qualified even though it does not need
      *> qualification", so D OF G is a legal spelling of D. 13.16.3 SR18 leaves an OCCURS clause impossible on a
      *> DYNAMIC LENGTH entry ("If a DYNAMIC LENGTH clause is specified, the only other clauses permitted are
      *> level-number, entry-name, PICTURE, USAGE, and VALUE"), so a Format-16 receiver can never carry a
      *> subscript either - the guard that dropped this program had nothing legal left to exclude.
      *>
      *> The SIZE-OF-absent arm used to refuse any receiver carrying a dataReferenceSuffix - a guard aimed at
      *> subscripts, which a suffix ALSO carries qualification through - so SET D OF G TO 2 fell into the Format-1
      *> numeric store and terminated on a raw runtime exception. kb/Work PB458.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULE, NOT MEASURED: 14.9.39.4 GR38 sets the current length to
      *> integer-2, so after SET ... TO 2 the item's content is its first 2 character positions ("AB") and
      *> FUNCTION LENGTH is 2 (15.50.4 - the current length of a dynamic-length item). GR39 initializes ADDED
      *> positions to spaces on a grow and never restores truncated content, so growing back to 4 gives "AB  ".
      *> Both arms are written over the SAME qualified receiver, so the two lines must agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458-SET-SIZE-QUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 H.
          05 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 WS-N PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO D OF G.
           SET D OF G TO 2.
           MOVE FUNCTION LENGTH(D OF G) TO WS-N.
           DISPLAY "BARE[" D OF G "]" " LEN=" WS-N.
           MOVE "ABCD" TO D OF H.
           SET SIZE OF D OF H TO 2.
           MOVE FUNCTION LENGTH(D OF H) TO WS-N.
           DISPLAY "EXPL[" D OF H "]" " LEN=" WS-N.
           SET D OF G TO 4.
           MOVE FUNCTION LENGTH(D OF G) TO WS-N.
           DISPLAY "GROW[" D OF G "]" " LEN=" WS-N.
           GOBACK.
END PROGRAM PB458-SET-SIZE-QUAL.
*>--- test
*> id: pb458-set-size-literal-over-limit
*> rules: [SR-14.9.39.3-34]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR34 - "Integer-2 shall be non-negative, and shall be equal to or less than the maximum
      *> size of data-name-3, as specified in 8.5.1.10, Dynamic-length elementary items." 8.5.1.10.1 makes that
      *> maximum the smallest of "the value declared in the LIMIT phrase", "the largest integer that can be stored
      *> in an item of the usage specified in the PREFIXED phrase", "the maximum permitted by the implementor", and
      *> 13.18.19.4 GR2 makes the LIMIT phrase's integer-1 the declared ceiling - so with LIMIT IS 8 the bound is
      *> 8 and integer-2 = 99 is decidably out of range at compile time.
      *> SR34 is a SYNTAX rule over Format 16's LITERAL alternative; 14.9.39.4 GR37/GR38's EC-STORAGE-NOT-AVAIL
      *> and clamp are the rules for arithmetic-expression-5 and are untouched. GR38 is unconditional for
      *> integer-2 precisely BECAUSE SR34 has already guaranteed the literal is in range.
      *> ⛔ The clamp used to stand in for the screen, in BOTH arms: SET SIZE OF D TO 99 and the bare SET D TO 99
      *> each compiled, ran, and left a length of 8. CobolDynString's own comment and docs/CONFORMANCE.md both
      *> asserted this screen existed. kb/Work PB458.
      *> Rejected at 2023 only: Format 16 is a COBOL-2023 introduction and takes the edition-band code below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO D
           SET SIZE OF D TO 99
           DISPLAY D
           STOP RUN.
*>--- test
*> id: pb458-set-size-literal-over-limit-bare
*> rules: [SR-14.9.39.3-34]
*> portable: unverified
*>---
      *> The SIZE-OF-absent arm of the SAME rule as pb458-set-size-literal-over-limit. ISO 14.9.39.2 Format 16 is
      *> SET [ SIZE OF ] data-name-3 TO { integer-2 | arithmetic-expression-5 }: SIZE OF is a BRACKET, so both
      *> spellings are the same format and 14.9.39.3 SR34 governs both - "Integer-2 shall be non-negative, and
      *> shall be equal to or less than the maximum size of data-name-3, as specified in 8.5.1.10."
      *> ⛔ ONE RULE, TWO ARMS, AND THE SECOND ARM IS THE ONE THAT GOES MISSING (feedback_two_arm_dispatch). The
      *> bare arm was a separate peek with its own receiver resolution, which is how it came to drop a QUALIFIED
      *> receiver as well; this fixture pins that the screen is now written once, for both. kb/Work PB458.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO D
           SET D TO 99
           DISPLAY D
           STOP RUN.
*>--- test
*> id: message-tag-refused-set-numeric-receiver
*> rules: [SR-14.9.39.3-35]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.39.3 SR35: "Data-name-4 and data-name-5 shall be message-tag data items." (cite.py --check
      *> 14.9.39.3 OK, SR 35.)
      *> The receiver data-name-4 is a numeric item and the sender is a message tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDSETNUMERICREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET N TO T
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDSETNUMERICREC.
*>--- test
*> id: message-tag-refused-set-numeric-sender
*> rules: [SR-14.9.39.3-35]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.39.3 SR35: "Data-name-4 and data-name-5 shall be message-tag data items." (cite.py --check
      *> 14.9.39.3 OK, SR 35.)
      *> The sender data-name-5 is a numeric item.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDSETNUMERICSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET T TO N
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDSETNUMERICSEN.
*>--- test
*> id: set-message-tag
*> rules: [SR-14.9.39.3-35, GR-14.9.39.4-40, GR-14.9.39.4-41, SR-8.4.3.1.3-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 - SET Format 17 (message-tag), ISO 14.9.39.2: SET data-name-4 TO { data-name-5 | NULL }.
      *> SR35: "Data-name-4 and data-name-5 shall be message-tag data items." (cite.py --check 14.9.39.3 OK, 35.)
      *> 14.9.39.1: the statement is for "setting the content of a message-tag data item to NULL or another
      *> message-tag". GR41: "If NULL is specified, the content of data-name-5 shall be set to that of the null
      *> value." GR40: "If data-name-5 is specified, the content of data-name-4 is moved to data-name-5."
      *> The two printed general rules name the receiver as data-name-5 where the format and 14.9.39.1 make it
      *> data-name-4 (the owner-approved reading, docs/CONFORMANCE.md D-SET17): data-name-4 is the receiver in both.
      *> Only the message control system makes a tag that is not NULL, so the content that can be observed
      *> here is the null content: SET T2 TO NULL makes T2 null (GR41), and SET T1 TO T2 copies that null content
      *> into T1 (GR40 as read). The relation condition `T = NULL` (8.8.4.2.1 item 9) observes each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETMSGTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 USAGE MESSAGE-TAG.
       01 T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           SET T2 TO NULL
           IF T2 = NULL
              DISPLAY "T2 NULL"
           ELSE
              DISPLAY "T2 NOT NULL"
           END-IF
           SET T1 TO T2
           IF T1 = NULL
              DISPLAY "T1 NULL"
           ELSE
              DISPLAY "T1 NOT NULL"
           END-IF
           IF T1 = T2
              DISPLAY "T1 SAME AS T2"
           ELSE
              DISPLAY "T1 NOT SAME AS T2"
           END-IF
           GOBACK.
       END PROGRAM SETMSGTAG.
