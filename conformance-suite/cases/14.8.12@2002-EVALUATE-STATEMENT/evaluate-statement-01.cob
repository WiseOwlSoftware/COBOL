      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2eva02_format_arms
      *> rules: [2002-FMT-14.8.12.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.1 - the selection-subject arms (identifier,
      *> literal, arithmetic-expression, boolean-expression, condition,
      *> TRUE, FALSE; ALSO), the selection-object arms ([NOT]
      *> identifier, literal, arithmetic-expression, boolean-expression
      *> and range-expression, condition, partial-expression, TRUE,
      *> FALSE, ANY), range-expression with THROUGH/THRU, arithmetic
      *> bounds and IN alphabet-name-1, several WHEN phrases sharing one
      *> imperative, "WHEN OTHER imperative-statement-2 END-EVALUATE",
      *> and an EVALUATE with no WHEN OTHER. N = 7, C = "G", B1 = 1010,
      *> B2 = 0101. §2002:14.8.12.3 GR3 assigns each subject; GR4 a)
      *> 1-6 analyse each pair ("If the selection object is the word
      *> ANY, the result is true"; for a condition or TRUE/FALSE "If the
      *> truth value of the selection subject and selection object
      *> match, the result of the analysis is true"; a partial
      *> expression has "the selection subject is placed to the left of
      *> the leading relational operator"; a range is subject >= left
      *> AND subject <= right, or with NOT subject < left OR subject >
      *> right; otherwise subject [NOT] = object); b) the first
      *> all-true WHEN is selected, c) a false pair ends that WHEN; GR5
      *> a)-c) run its imperative, else WHEN OTHER, else nothing.
      *>  S1 N ALSO C ALSO N + 1: WHEN 7 ALSO "B" ALSO 8 fails on "B";
      *>     NOT 3 ALSO NOT "B" ALSO NOT N: 7 <> 3, G <> B, 8 <> 7
      *>                                        -> S1 NOT-OBJECTS
      *>  S2 C WHEN "A" THRU "M" IN MY-ALPHA (NATIVE)  -> S2 RANGE-IN
      *>  S3 C WHEN NOT "A" THROUGH "C": G > C         -> S3 NOT-RANGE
      *>  S4 N WHEN > 9 (false) WHEN > 5 (true)        -> S4 PARTIAL
      *>  S5 TRUE ALSO FALSE WHEN N > 5 ALSO N < 5     -> S5 TRUE-FALSE
      *>  S6 N > 5 WHEN FALSE (no match) WHEN TRUE     -> S6 COND-TRUE
      *>  S7 B1 B-AND B2 = 0000 WHEN B"0000"           -> S7 BOOL-SUBJ
      *>  S8 B1 WHEN NOT B2 B-OR B"0000": 1010 <> 0101 -> S8 NOT-BOOL
      *>  S9 N ALSO C WHEN ANY ALSO "G"                -> S9 ANY
      *>  S10 literal subject 7 WHEN N                 -> S10 LIT-SUBJ
      *>  S11 N WHEN 1 WHEN 7 (one imperative)         -> S11 TWO-WHEN
      *>  S12 N WHEN NOT N * 1 (7 = 7, false) WHEN N * 1
      *>                                               -> S12 ARITH-OBJ
      *>  S13 N WHEN N - 2 THRU N + 2 (5 .. 9)         -> S13 ARITH-RANGE
      *>  S14 N WHEN 1 only: no WHEN selected, no WHEN OTHER, so nothing
      *>      runs and the next statement prints       -> S14 NONE
      *> Each line fails if an arm is parsed into another shape (a NOT
      *> applied to the wrong operand, a partial expression not spliced
      *> onto the subject) or a pair is mis-analysed; every EVALUATE but
      *> S14 has a WHEN OTHER that prints "OTHER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVA02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC 99 VALUE 7.
       01 C   PIC X  VALUE "G".
       01 B1  PIC 1(4) USAGE BIT VALUE B"1010".
       01 B2  PIC 1(4) USAGE BIT VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE N ALSO C ALSO N + 1
             WHEN 7 ALSO "B" ALSO 8 DISPLAY "S1 WRONG"
             WHEN NOT 3 ALSO NOT "B" ALSO NOT N
               DISPLAY "S1 NOT-OBJECTS"
             WHEN OTHER DISPLAY "S1 OTHER"
           END-EVALUATE
           EVALUATE C
             WHEN "A" THRU "M" IN MY-ALPHA DISPLAY "S2 RANGE-IN"
             WHEN OTHER DISPLAY "S2 OTHER"
           END-EVALUATE
           EVALUATE C
             WHEN NOT "A" THROUGH "C" DISPLAY "S3 NOT-RANGE"
             WHEN OTHER DISPLAY "S3 OTHER"
           END-EVALUATE
           EVALUATE N
             WHEN > 9 DISPLAY "S4 WRONG"
             WHEN > 5 DISPLAY "S4 PARTIAL"
             WHEN OTHER DISPLAY "S4 OTHER"
           END-EVALUATE
           EVALUATE TRUE ALSO FALSE
             WHEN N > 5 ALSO N < 5 DISPLAY "S5 TRUE-FALSE"
             WHEN OTHER DISPLAY "S5 OTHER"
           END-EVALUATE
           EVALUATE N > 5
             WHEN FALSE DISPLAY "S6 WRONG"
             WHEN TRUE DISPLAY "S6 COND-TRUE"
             WHEN OTHER DISPLAY "S6 OTHER"
           END-EVALUATE
           EVALUATE B1 B-AND B2
             WHEN B"0000" DISPLAY "S7 BOOL-SUBJ"
             WHEN OTHER DISPLAY "S7 OTHER"
           END-EVALUATE
           EVALUATE B1
             WHEN NOT B2 B-OR B"0000" DISPLAY "S8 NOT-BOOL"
             WHEN OTHER DISPLAY "S8 OTHER"
           END-EVALUATE
           EVALUATE N ALSO C
             WHEN ANY ALSO "G" DISPLAY "S9 ANY"
             WHEN OTHER DISPLAY "S9 OTHER"
           END-EVALUATE
           EVALUATE 7
             WHEN N DISPLAY "S10 LIT-SUBJ"
             WHEN OTHER DISPLAY "S10 OTHER"
           END-EVALUATE
           EVALUATE N
             WHEN 1 WHEN 7 DISPLAY "S11 TWO-WHEN"
             WHEN OTHER DISPLAY "S11 OTHER"
           END-EVALUATE
           EVALUATE N
             WHEN NOT N * 1 DISPLAY "S12 WRONG"
             WHEN N * 1 DISPLAY "S12 ARITH-OBJ"
             WHEN OTHER DISPLAY "S12 OTHER"
           END-EVALUATE
           EVALUATE N
             WHEN N - 2 THRU N + 2 DISPLAY "S13 ARITH-RANGE"
             WHEN OTHER DISPLAY "S13 OTHER"
           END-EVALUATE
           EVALUATE N
             WHEN 1 DISPLAY "S14 WRONG"
           END-EVALUATE
           DISPLAY "S14 NONE"
           GOBACK.
       END PROGRAM G2EVA02.
      *>--- test
      *> id: g2-evaluate-through-cd-operands
      *> rules: [2002-GR-14.8.12.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.3 GR2 - "The manner of determining the range of
      *> values specified by the THROUGH phrase is described in 14.6.7".
      *> §2002:14.6.7 GR1: when the range is defined by numeric
      *> values it "includes literal-1, literal-2, and all algebraic
      *> values between literal-1 and literal-2". The range operands
      *> (identifier-3, identifier-4) and the subject are items of a CD
      *> record.
      *>  EV : subject N2 (CD) = 50 against literal ranges -> EV=MID
      *>  EV2: subject WV against LO (CD, 12) THRU HI (CD, 20) for
      *>       WV = 12, 15, 20, 21 (both bounds are in the range)
      *>                              -> EV2=IN, IN, IN, OUT
      *>  EV3 (context, not a witness of GR2): HI THRU LO with WV = 15.
      *>       §2002:14.8.12.3 GR4 - "If the selection object is a
      *>       range-expression, the pair is considered to be a
      *>       conditional expression" of the form subject >= left-part
      *>       AND subject <= right-part, false for 15 >= 20 -> EV3=OUT
      *> Why each leg can fail: a range test that excludes a bound, or
      *> CD items not read as range operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WV PIC 9(3).
       01 K  PIC 9.
       01 VT.
          05 FILLER PIC 9(3) VALUE 12.
          05 FILLER PIC 9(3) VALUE 15.
          05 FILLER PIC 9(3) VALUE 20.
          05 FILLER PIC 9(3) VALUE 21.
       01 VR REDEFINES VT.
          05 VV PIC 9(3) OCCURS 4.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC.
          05 N2     PIC 9(3).
          05 LO     PIC 9(3).
          05 HI     PIC 9(3).
          05 FILLER PIC X(78).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 50 TO N2.
           EVALUATE N2
               WHEN 0 THRU 9 DISPLAY "EV=LOW"
               WHEN 10 THRU 99 DISPLAY "EV=MID"
               WHEN OTHER DISPLAY "EV=HIGH"
           END-EVALUATE.
           MOVE 12 TO LO. MOVE 20 TO HI.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               MOVE VV(K) TO WV
               EVALUATE WV
                   WHEN LO THRU HI DISPLAY "EV2=IN"
                   WHEN OTHER DISPLAY "EV2=OUT"
               END-EVALUATE
           END-PERFORM.
           MOVE 15 TO WV.
           EVALUATE WV
               WHEN HI THRU LO DISPLAY "EV3=IN"
               WHEN OTHER DISPLAY "EV3=OUT"
           END-EVALUATE.
           GOBACK.
       END PROGRAM G2EVL01.
      *>--- test
      *> id: g2eva03_cd_range_alphabet
      *> rules: [2002-SR-14.8.12.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR3 - "Alphabet-name-1 may be specified only
      *> when the literals or identifiers specified in the THROUGH
      *> phrase are of class alphabetic, alphanumeric, or national" ...
      *> "otherwise, alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence". The range operands
      *> are output-CD fields of class alphanumeric: SYMBOLIC
      *> DESTINATION SD1 (§2002:A.1.2.3 GR16d) and STATUS KEY SK
      *> (GR16c); both alphabets used define alphanumeric sequences.
      *> §2002:14.6.7: "When the IN alphabet-name phrase is specified,
      *> the collating sequence used for range evaluation is the
      *> collating sequence defined by that alphabet." Under REV
      *> (§2002:12.2.6.3 GR7k: "The order in which the literals appear
      *> in the ALPHABET clause specifies, in ascending sequence, the
      *> ordinal number of the character") Z = 0, M = 13, A = 25; the
      *> space, not in the literal, sorts above them all (GR7k 3).
      *> SD1 = "A", SK = "Z", subject X = "M". The program collating
      *> sequence is the native one.
      *>  E1 SD1 THRU SK IN ALPHA1 (NATIVE): A <= M <= Z    -> E1 IN
      *>  E2 SK THRU SD1 IN REV: Z(0) <= M(13) <= A(25)     -> E2 IN
      *>     (native order would make the range Z..A empty, so E2 fails
      *>     if the alphabet is ignored)
      *> The refusals beside it: numeric CD operands TL THRU DC with
      *> IN ALPHA1 (g2eva04), and the alphanumeric CD operands with the
      *> national alphabet NREV (g2eva05). COBOL0903 is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVA03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA1 IS NATIVE
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(12) VALUE "M".
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "A" TO SD1.
           MOVE "Z" TO SK.
           EVALUATE X
             WHEN SD1 THRU SK IN ALPHA1 DISPLAY "E1 IN"
             WHEN OTHER DISPLAY "E1 OUT"
           END-EVALUATE.
           EVALUATE X
             WHEN SK THRU SD1 IN REV DISPLAY "E2 IN"
             WHEN OTHER DISPLAY "E2 OUT"
           END-EVALUATE.
           GOBACK.
       END PROGRAM G2EVA03.
      *>--- test
      *> id: g2eva04_cd_range_alphabet_numeric
      *> rules: [2002-SR-14.8.12.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR3 - "Alphabet-name-1 may be specified only
      *> when the literals or identifiers specified in the THROUGH
      *> phrase are of class alphabetic, alphanumeric, or national".
      *> TL (TEXT LENGTH) and DC (DESTINATION COUNT) of an output CD are
      *> integers (§2002:A.1.2.3 GR16a, GR16b), class numeric, so IN
      *> ALPHA1 is refused at the EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVA04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA1 IS NATIVE
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(12) VALUE "M".
       01 W PIC 9(4) VALUE 5.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE W
             WHEN TL THRU DC IN ALPHA1 DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
       END PROGRAM G2EVA04.
      *>--- test
      *> id: g2eva05_cd_range_national_alphabet
      *> rules: [2002-SR-14.8.12.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR3 - "otherwise, alphabet-name-1 shall
      *> reference an alphabet that defines an alphanumeric collating
      *> sequence". SD1 and SK of an output CD are alphanumeric
      *> (§2002:A.1.2.3 GR16c, GR16d), not national, and NREV is
      *> declared FOR NATIONAL, so IN NREV is refused at the EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVA05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA1 IS NATIVE
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(12) VALUE "M".
       01 W PIC 9(4) VALUE 5.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
             WHEN SD1 THRU SK IN NREV DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
       END PROGRAM G2EVA05.
      *>--- test
      *> id: g2evr00_range_same_class_accepted
      *> rules: [2002-SR-14.8.12.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."  The accepted companion of the four
      *> refusals g2evr01..04: ranges whose two ends share one class
      *> that SR4 does not exclude (alphanumeric, numeric, national)
      *> compile and select by value. §2002:14.8.12.3 GR4 turns the pair
      *> into "selection-subject >= left-part AND selection-subject <=
      *> right-part"; "The result of the analysis is the truth value of
      *> the resulting conditional expression" (cite.py OK, GR4).
      *>   A-IN   "BB" >= "AA" and "BB" <= "ZZ"            (alphanumeric)
      *>   N-IN   12 >= 10 and 12 <= 20                    (numeric)
      *>   N-OUT  25 > 20, so the range is false, OTHER     (numeric)
      *>   U-IN   N"BB" >= N"AA" and N"BB" <= N"ZZ"        (national)
      *> A refusal of any same-class range, or a wrong selection, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVR00.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A  PIC X(2) VALUE "BB".
       01 WS-AL PIC X(2) VALUE "AA".
       01 WS-AH PIC X(2) VALUE "ZZ".
       01 WS-N  PIC 99   VALUE 12.
       01 WS-U  PIC N(2) VALUE N"BB".
       01 WS-UL PIC N(2) VALUE N"AA".
       01 WS-UH PIC N(2) VALUE N"ZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-A
               WHEN WS-AL THRU WS-AH
                   DISPLAY "A-IN"
               WHEN OTHER
                   DISPLAY "A-OUT"
           END-EVALUATE
           EVALUATE WS-N
               WHEN 10 THRU 20
                   DISPLAY "N-IN"
               WHEN OTHER
                   DISPLAY "N-OUT"
           END-EVALUATE
           MOVE 25 TO WS-N
           EVALUATE WS-N
               WHEN 10 THRU 20
                   DISPLAY "N-IN"
               WHEN OTHER
                   DISPLAY "N-OUT"
           END-EVALUATE
           EVALUATE WS-U
               WHEN WS-UL THRU WS-UH
                   DISPLAY "U-IN"
               WHEN OTHER
                   DISPLAY "U-OUT"
           END-EVALUATE
           GOBACK.
       END PROGRAM G2EVR00.
      *>--- test
      *> id: g2evr01_range_object_class_refused
      *> rules: [2002-SR-14.8.12.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."
      *>   cite.py --check "§2002:14.8.12.2 SR4" "The two operands in a
      *>   range-expression shall be of the same class and shall not be
      *>   of class boolean, object or pointer" -> OK
      *> Leg: class OBJECT. WS-LO and WS-HI are USAGE OBJECT REFERENCE,
      *> class object; a range with object ends is refused.
      *> Every other line is legal 2002 source, so the one diagnosis is
      *> SR4 at the WHEN line; g2evr00_range_same_class_accepted is the
      *> same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S  USAGE OBJECT REFERENCE.
       01 WS-LO USAGE OBJECT REFERENCE.
       01 WS-HI USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-S
               WHEN WS-LO THRU WS-HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: g2evr02_range_pointer_class_refused
      *> rules: [2002-SR-14.8.12.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."
      *>   cite.py --check "§2002:14.8.12.2 SR4" "The two operands in a
      *>   range-expression shall be of the same class and shall not be
      *>   of class boolean, object or pointer" -> OK
      *> Leg: class POINTER. WS-LO and WS-HI are USAGE POINTER, class
      *> pointer; a range with pointer ends is refused.
      *> Every other line is legal 2002 source, so the one diagnosis is
      *> SR4 at the WHEN line; g2evr00_range_same_class_accepted is the
      *> same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVR02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S  USAGE POINTER.
       01 WS-LO USAGE POINTER.
       01 WS-HI USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-S
               WHEN WS-LO THRU WS-HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: g2evr03_range_boolean_class_refused
      *> rules: [2002-SR-14.8.12.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."
      *>   cite.py --check "§2002:14.8.12.2 SR4" "The two operands in a
      *>   range-expression shall be of the same class and shall not be
      *>   of class boolean, object or pointer" -> OK
      *> Leg: class BOOLEAN. WS-LO and WS-HI are PIC 1(2) boolean
      *> items, class boolean; a range with boolean ends is refused.
      *> The subject is alphanumeric so that no rule about a boolean
      *> SUBJECT is in play: the one diagnosis is SR4 on the operands.
      *> Every other line is legal 2002 source, so the one diagnosis is
      *> SR4 at the WHEN line; g2evr00_range_same_class_accepted is the
      *> same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVR03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S  PIC X(2) VALUE "01".
       01 WS-LO PIC 1(2) VALUE B"00".
       01 WS-HI PIC 1(2) VALUE B"11".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-S
               WHEN WS-LO THRU WS-HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: g2evr04_range_mixed_class_refused
      *> rules: [2002-SR-14.8.12.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."
      *>   cite.py --check "§2002:14.8.12.2 SR4" "The two operands in a
      *>   range-expression shall be of the same class and shall not be
      *>   of class boolean, object or pointer" -> OK
      *> Leg: SAME CLASS. WS-LO is PIC N(2), class national; WS-HI is
      *> PIC X(2), class alphanumeric: two classes in one range.
      *> Every other line is legal 2002 source, so the one diagnosis is
      *> SR4 at the WHEN line; g2evr00_range_same_class_accepted is the
      *> same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EVR04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S  PIC X(2) VALUE "BB".
       01 WS-LO PIC N(2) VALUE N"AA".
       01 WS-HI PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-S
               WHEN WS-LO THRU WS-HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: g2eva01_communication_section_operands
      *> rules: [2002-SR-14.8.12.2-8, 2002-GR-14.8.12.3-3, 2002-GR-14.8.12.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> EVALUATE whose selection subjects and objects are items of the
      *> COMMUNICATION SECTION: implicit CD data-names TL (TEXT LENGTH,
      *> "an integer of 4 digits, without an operational sign", and SD1
      *> (SYMBOLIC DESTINATION, "an elementary alphanumeric data item of
      *> 12 characters"), §2002:A.1.2.3 GR16, and the input-CD record
      *> item MC PIC 9(6). TL=3, SD1="AB", MC=7, W=3 (working storage).
      *> §2002:14.8.12.3 GR3 assigns each subject: a) an identifier "is
      *> assigned the value and class of the data item"; b) a literal
      *> its own; c) an arithmetic expression a numeric value; e) a
      *> condition a truth value; f) TRUE/FALSE a truth value.
      *> §2002:14.8.12.2 SR8: a partial-expression object "is treated as
      *> though it were specified as condition-2" built by preceding it
      *> with the subject; the subject is treated as TRUE (SR5 lists the
      *> partial forms). §2002:14.8.12.3 GR4a 1-6 analyse each pair;
      *> b) the first all-true WHEN is taken; c) a false pair ends that
      *> WHEN.
      *> T1 TL WHEN 3.0: a) numeric class, 3 = 3.0      T1 NUMERIC-EQ
      *> T2 TL WHEN > 5 (SR8: TL > 5 false) WHEN 1 THRU 2 (a5: false)
      *>    WHEN NOT 1 THRU 2 (TL < 1 OR TL > 2 true)   T2 NOT1-2
      *> T3 TL ALSO SD1: ANY ALSO "AC" (a1 true, SD1 = "AC" false);
      *>    IS POSITIVE ALSO "AB" (SR8 TL IS POSITIVE, §2002:8.8.4.1.6.2
      *>    GR1 "greater than zero"; SD1 = "AB" space-padded) T3 POS-AB
      *> T4 SD1 WHEN IS NUMERIC (§2002:8.8.4.1.3.3 GR2a: not all
      *>    digits, false) WHEN IS NOT NUMERIC (true)    T4 NOT-NUMERIC
      *> T5 TRUE ALSO MC: TL > W ALSO 7 (a3: 3 > 3 false, c: stop);
      *>    TL = W ALSO MC (true, MC = MC)              T5 TL=W MC
      *> T6 MC + TL WHEN 10: c) numeric 10              T6 SUM10
      *> T7 TL > 2 ALSO FALSE WHEN TRUE ALSO TL = 0: e) true matches
      *>    TRUE (a4); f) FALSE matches the false TL = 0 (a3) T7 COND
      *> T8 W WHEN TL THRU MC: a5 3 >= 3 AND 3 <= 7     T8 RANGE-CD
      *> T9 literal 3 WHEN TL: b) literal subject, a6   T9 LIT-SUBJ
      *> Each line fails if a CD operand loses its class (TL compared as
      *> "0003" with "3.0"), a partial expression is not spliced onto
      *> the subject, or pairs are mis-analysed. COBOL0903 (obsolete
      *> communication facility, §2002:G.2) is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2E1M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 3.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 CDREC.
          02 QN PIC X(12).
          02 FILLER PIC X(69).
          02 MC PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 3 TO TL
           MOVE "AB" TO SD1
           MOVE 7 TO MC
           EVALUATE TL
             WHEN 3.0 DISPLAY "T1 NUMERIC-EQ"
             WHEN OTHER DISPLAY "T1 OTHER"
           END-EVALUATE
           EVALUATE TL
             WHEN > 5 DISPLAY "T2 GT5"
             WHEN 1 THRU 2 DISPLAY "T2 1-2"
             WHEN NOT 1 THRU 2 DISPLAY "T2 NOT1-2"
           END-EVALUATE
           EVALUATE TL ALSO SD1
             WHEN ANY ALSO "AC" DISPLAY "T3 AC"
             WHEN IS POSITIVE ALSO "AB" DISPLAY "T3 POS-AB"
             WHEN OTHER DISPLAY "T3 OTHER"
           END-EVALUATE
           EVALUATE SD1
             WHEN IS NUMERIC DISPLAY "T4 NUMERIC"
             WHEN IS NOT NUMERIC DISPLAY "T4 NOT-NUMERIC"
             WHEN OTHER DISPLAY "T4 OTHER"
           END-EVALUATE
           EVALUATE TRUE ALSO MC
             WHEN TL > W ALSO 7 DISPLAY "T5 WRONG"
             WHEN TL = W ALSO MC DISPLAY "T5 TL=W MC"
             WHEN OTHER DISPLAY "T5 OTHER"
           END-EVALUATE
           EVALUATE MC + TL
             WHEN 10 DISPLAY "T6 SUM10"
             WHEN OTHER DISPLAY "T6 OTHER"
           END-EVALUATE
           EVALUATE TL > 2 ALSO FALSE
             WHEN TRUE ALSO TL = 0 DISPLAY "T7 COND"
             WHEN OTHER DISPLAY "T7 OTHER"
           END-EVALUATE
           EVALUATE W
             WHEN TL THRU MC DISPLAY "T8 RANGE-CD"
             WHEN OTHER DISPLAY "T8 OTHER"
           END-EVALUATE
           EVALUATE 3
             WHEN TL DISPLAY "T9 LIT-SUBJ"
             WHEN OTHER DISPLAY "T9 OTHER"
           END-EVALUATE
           GOBACK.
       END PROGRAM G2E1M.
