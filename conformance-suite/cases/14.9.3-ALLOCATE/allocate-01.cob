      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: allocate-standard-below-2002
      *> rules: [GR-14.9.3.4-1]
      *>---
      *> The OPTIONS paragraph (ARITHMETIC IS STANDARD) and the >>TURN
      *> directive are COBOL-2002 introductions, so COBOL-85 refuses
      *> the program that the 2002 golden allocate-standard-sdidi-amount
      *> accepts (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCSB.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
           ALLOCATE 3 CHARACTERS RETURNING P.
           STOP RUN.
      *>--- test
      *> id: allocate-standard-sdidi-amount
      *> rules: [GR-14.9.3.4-1, GR-14.9.3.4-5]
      *> accept: [2002]
      *>---
      *> ALLOCATE arithmetic-expression-1 CHARACTERS under ARITHMETIC IS
      *> STANDARD (kb/Work PB5619). The count is a standard intermediate
      *> value, rounded and range-tested as it is, not landed at a
      *> fixed scale first.
      *> §2002:14.8.3.3 GR1: "If arithmetic-expression-1 does not
      *> evaluate to an integer, the result is rounded up to the next
      *> whole number."
      *> T1 count = 1 + 1 + 1 / 10**20 = 2.00000000000000000001, inside
      *>    the 32-digit standard intermediate. Rounded up it is 3, so
      *>    a 3-character cell: the MOVE of "ABC" fits. A scale-6
      *>    landing read it as 2 and the MOVE failed EC-BOUND-PTR.
      *> T2 count = 10 ** 40, an integer past every carrier: the
      *>    storage is not available, so P is NULL and the nonfatal
      *>    EC-STORAGE-NOT-AVAIL is handled (the same outcome as the
      *>    native-float arm, pb151_allocate); it is not a size error
      *>    that ends the run unit.
      *> ARITHMETIC IS STANDARD is a 2002-2014 clause (2023 removed it,
      *> COBOL0807), so the golden is accepted at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCSD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 B3 PIC X(3) BASED.
       01 ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-AVAIL.
       H1-P.
           DISPLAY "HANDLED=EC-STORAGE-NOT-AVAIL".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
           ALLOCATE ONE + ONE + ONE / 100000000000000000000
               CHARACTERS RETURNING P.
           SET ADDRESS OF B3 TO P.
           MOVE "ABC" TO B3.
           DISPLAY "T1=" B3.
           ALLOCATE 10 ** 40 CHARACTERS RETURNING P.
           IF P = NULL DISPLAY "T2 NULL" ELSE DISPLAY "T2 CELL"
           END-IF.
           GOBACK.
       END PROGRAM ALLOCSD.
      *>--- test
      *> id: pb231_national_byte_window
      *> rules: [GR-14.9.3.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231NATW.
      *> kb/Work PB231 - THE OTHER THREE SURFACES OF THE ONE BYTE-
      *> WINDOW CARRIAGE GATE OVER A NATIONAL LEAF: REDEFINES, THE
      *> IN-CLASS OCCURS STRIDE, AND THE EXTERNAL RUN-UNIT CELL. THE
      *> BASED/ALLOCATE SURFACE IS 2002/pb231_based_national_leaf; ALL
      *> FOUR ROUTE THROUGH DataBinder.ByteWindowResidueOf AND
      *> ByteWindowResidueDriftTests PINS THAT THEY AGREE.
      *> THE LAW BEING OBSERVED: A SHARED STORAGE AREA IS BYTE-
      *> ADDRESSED, SO A MEMBER OCCUPIES ITS STORAGE EXTENT AND NOT ITS
      *> CHARACTER-POSITION COUNT. 13.18.44.4 GR1 SAYS SO IN SO MANY
      *> WORDS - "STORAGE ASSOCIATION FOR THE SUBJECT OF THE ENTRY
      *> STARTS AT THE FIRST BIT OF THE DATA ITEM REFERENCED BY
      *> data-name-2 AND CONTINUES OVER AN AREA SUFFICIENT TO CONTAIN
      *> THE NUMBER OF BITS REQUIRED BY THE DATA ITEM REFERENCED BY THE
      *> SUBJECT OF THE ENTRY" - AND 13.18.60.4 GR8 MAKES A NATIONAL
      *> CHARACTER'S SIZE THE IMPLEMENTOR'S; WiseOwl COBOL PINS TWO BYTES,
      *> UTF-16BE (D-N1).
      *> (1) REDEFINES. C IS PIC X(8); D REDEFINES IT AS PIC N(4),
      *> WHICH IS EIGHT BYTES - THE SAME AREA. 13.18.44.4 GR2: "WHEN
      *> THE SAME STORAGE AREA IS DEFINED BY MORE THAN ONE DATA
      *> DESCRIPTION ENTRY, THE DATA-NAME ASSOCIATED WITH ANY OF THOSE
      *> DATA DESCRIPTION ENTRIES MAY BE USED TO REFERENCE THAT STORAGE
      *> AREA." MOVE N"WXYZ" TO D THEN SHOWS THROUGH C AS THE FOUR
      *> UTF-16BE PAIRS 00 57 / 00 58 / 00 59 / 00 5A. FUNCTION ORD IS
      *> THE BYTE VALUE + 1 (15.70.1 - "THE LOWEST ORDINAL POSITION IS
      *> 1"), SO BYTE 0 = 0x00 -> 1, BYTE 1 = 0x57 = 87 -> 88, AND
      *> BYTE 7 = 0x5A = 90 -> 91. A CHARACTER-POSITION READ WOULD HAVE
      *> PUT "WXYZ" IN BYTES 0-3 AND LEFT 4-7 UNTOUCHED.
      *> (2) THE IN-CLASS OCCURS STRIDE. KT IS PIC N(2) OCCURING 3, SO
      *> EACH OCCURRENCE IS FOUR BYTES AND OCCURRENCE 2 STARTS AT BYTE
      *> 4 - KX(5:1) AND KX(6:1) ARE ITS FIRST PAIR. 13.18.44 LAYS THE
      *> OCCURRENCES END TO END IN THE ONE BACKING; A TWO-BYTE STRIDE
      *> WOULD HAVE PUT OCCURRENCE 2 AT BYTE 2 AND OVERLAPPED
      *> OCCURRENCE 1. N"AB" IS 00 41 00 42, SO KX(5:1) -> ORD 1,
      *> KX(6:1) -> ORD 66, KX(7:1) -> ORD 1, KX(8:1) -> ORD 67, AND
      *> OCCURRENCE 1 (KX(1:4)) IS STILL THE NATIONAL SPACES THE
      *> INITIAL STATE GAVE IT: 00 20 00 20 -> ORD 1 33.
      *> (3) THE EXTERNAL RUN-UNIT CELL (13.18.22 - ONE STORAGE COPY
      *> PER NAME PER RUN UNIT). A NATIONAL LEAF AND AN ALPHANUMERIC
      *> LEAF SHARE THE SAME CELL AND EACH READS BACK ITS OWN VALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 C PIC X(8).
          05 D REDEFINES C PIC N(4).
       01 K.
          05 KT PIC N(2) OCCURS 3.
       01 KX REDEFINES K PIC X(12).
       01 E EXTERNAL.
          05 E-N PIC N(2).
          05 E-X PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"WXYZ" TO D
           DISPLAY "D=[" D "]"
           DISPLAY "CORD=" FUNCTION ORD(C(1:1)) " "
               FUNCTION ORD(C(2:1)) " " FUNCTION ORD(C(7:1)) " "
               FUNCTION ORD(C(8:1))
           MOVE N"AB" TO KT(2)
           DISPLAY "KT2=[" KT(2) "]"
           DISPLAY "KORD=" FUNCTION ORD(KX(1:1)) " "
               FUNCTION ORD(KX(2:1)) " " FUNCTION ORD(KX(5:1)) " "
               FUNCTION ORD(KX(6:1)) " " FUNCTION ORD(KX(7:1)) " "
               FUNCTION ORD(KX(8:1))
           MOVE N"PQ" TO E-N
           MOVE "RS" TO E-X
           DISPLAY "E-N=[" E-N "] E-X=[" E-X "]"
           GOBACK.
       END PROGRAM PB231NATW.
      *>--- test
      *> id: stepd_based_comp_leaf
      *> rules: [GR-14.9.3.4-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPDBCL.
      *> THE STEP D SECOND-GATE WIDENING (kb/Work PB164's LAST HALF;
      *> DESIGN-data-model 2.3 STEP D ITEM 4) - A BASED RECORD WITH A
      *> COMP LEAF IS ORDINARY, CELL-BACKED STORAGE. IT REPLACES THE
      *> NEGATIVE FIXTURE pb151-based-comp-leaf, WHICH PINNED THE OLD
      *> POSTURE (COBOL1695 AT BIND); THAT POSTURE REJECTED LEGAL
      *> COBOL. THE DERIVATION IS ONE-DIRECTIONAL:
      *>   13.18.5.3 SR1/SR2 - THE ONLY RESTRICTIONS ON THE SUBJECT OF
      *>   A BASED ENTRY ARE "SHALL NOT BE OF CLASS OBJECT" AND "SHALL
      *>   NOT BE A DYNAMIC-LENGTH ELEMENTARY ITEM OR A VARIABLE-LENGTH
      *>   GROUP". A GROUP WITH A COMP/COMP-3/COMP-1 LEAF IS NEITHER,
      *>   AND NO SYNTAX RULE ANYWHERE CONDITIONS BASED ON USAGE.
      *>   14.9.3.3 SR1 - ALLOCATE'S ONLY DEMAND ON data-name-1 IS THE
      *>   BASED CLAUSE; 14.9.3.4 GR3 - THE AMOUNT ALLOCATED IS "THE
      *>   NUMBER OF BYTES REQUIRED TO HOLD AN ITEM AS DESCRIBED BY
      *>   data-name-1" (2 + 2 + 4 = 8 HERE), A BYTE QUANTITY THE
      *>   USAGES ANSWER: 13.18.60.4 GR4 (BINARY, "A RADIX OF 2"),
      *>   GR11 (PACKED-DECIMAL, "A RADIX OF 10 ... THE MINIMUM
      *>   POSSIBLE CONFIGURATION"), AND THE PB164 WAVE-2 IEEE PIN.
      *> THE WINDOW IS READ OVER THE POINTER-DEREF BRIDGE - A SECOND
      *> BASED ENTRY ADDRESSING THE SAME CELL - WITH FUNCTION ORD
      *> (15.70.1: "THE ORDINAL POSITION OF argument-1 IN THE PROGRAM
      *> COLLATING SEQUENCE. THE LOWEST ORDINAL POSITION IS 1", SO ORD
      *> IS THE CHARACTER'S CODE + 1), NEVER A SELF-INVERSE ROUND TRIP.
      *> A BYTE b STANDS FOR THE CHARACTER U+00bb, EXCEPT THE BYTE FF,
      *> WHICH IS U+FFFF - THE NATIVE HIGH-VALUE (8.3.3.6.4 GR6; OWNER
      *> DECISIONS kb/Work R52 + PB1759, THE STORAGE-BYTE LAW, DESIGN
      *> WISEOWL_COBOL_FILES D29) - SO THE FF BYTE READS AS ORD 65536:
      *>   -2 IN S9(4) COMP  = FF FE (TWO'S COMPLEMENT, BIG-ENDIAN)
      *>   -123 IN S9(3) COMP-3 = 12 3D (BCD + THE D SIGN NIBBLE)
      *>   1.5 IN COMP-1     = 3F C0 00 00 (IEEE 754 binary32)
      *> THE BYTE->TYPED DIRECTION THEN PROVES THE CODEC IS AN
      *> INVOLUTION (THE R40 SIGN-LANE LESSON): BYTES WRITTEN THROUGH
      *> THE X VIEW WITH FUNCTION CHAR (15.15.1 - THE INVERSE OF ORD)
      *> DECODE AS 258 AND +223, AND FF FE READS BACK AS -2.
      *> FREE TAKES THE POINTER, NOT THE RECORD (14.9.15.3 SR1).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R BASED.
          05 R-N PIC S9(4) COMP.
          05 R-P PIC S9(3) COMP-3.
          05 R-F USAGE COMP-1.
       01 RB PIC X(8) BASED.
       01 WS-P USAGE POINTER.
       01 WS-V5 PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE R RETURNING WS-P
           SET ADDRESS OF RB TO WS-P
           MOVE -2 TO R-N
           MOVE -123 TO R-P
           MOVE 1.5 TO R-F
           DISPLAY FUNCTION ORD(RB(1:1)) " " FUNCTION ORD(RB(2:1)) " "
               FUNCTION ORD(RB(3:1)) " " FUNCTION ORD(RB(4:1))
           DISPLAY FUNCTION ORD(RB(5:1)) " " FUNCTION ORD(RB(6:1)) " "
               FUNCTION ORD(RB(7:1)) " " FUNCTION ORD(RB(8:1))
           MOVE FUNCTION CHAR(2) TO RB(1:1)
           MOVE FUNCTION CHAR(3) TO RB(2:1)
           MOVE FUNCTION CHAR(35) TO RB(3:1)
           MOVE FUNCTION CHAR(61) TO RB(4:1)
           MOVE R-N TO WS-V5
           DISPLAY WS-V5
           MOVE R-P TO WS-V5
           DISPLAY WS-V5
           MOVE FUNCTION CHAR(256) TO RB(1:1)
           MOVE FUNCTION CHAR(255) TO RB(2:1)
           IF R-N = -2
               DISPLAY "SIGN-OK"
           ELSE
               DISPLAY "SIGN-BAD"
           END-IF
           FREE WS-P
           GOBACK.
       END PROGRAM STEPDBCL.
      *>--- test
      *> id: pb231_based_pointer_leaf
      *> rules: [GR-14.9.3.4-3, GR-14.9.3.4-4, GR-14.9.3.4-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231PTRL.
      *> kb/Work PB231 - A BASED RECORD WITH A POINTER-CLASS LEAF IS
      *> ORDINARY, CELL-BACKED STORAGE. IT RETIRES THE LAST OF THE
      *> THREE BOUNDARIES conformance:negative/pb164-based-national-leaf
      *> PINNED - THE FIRST WAS THE USAGE BIT ONE
      *> (2002/pb231_based_bit_leaf), THE SECOND THE NATIONAL ONE
      *> (2002/pb231_based_national_leaf) - THE SAME WAY
      *> 2023/stepd_based_comp_leaf RETIRED pb151-based-comp-leaf: THE
      *> BIND-TIME COBOL1695 WAS REJECTING LEGAL COBOL, AND THAT
      *> FIXTURE IS DELETED IN THIS CHANGE SET.
      *> THE DERIVATION IS ONE-DIRECTIONAL AND USES NO ORACLE:
      *>   13.18.5.3 SR1/SR2 - THE ONLY RESTRICTIONS ON THE SUBJECT OF
      *>   A BASED ENTRY ARE "THE SUBJECT OF THE ENTRY SHALL NOT BE OF
      *>   CLASS OBJECT" AND "SHALL NOT BE A DYNAMIC-LENGTH ELEMENTARY
      *>   ITEM OR A VARIABLE-LENGTH GROUP". A DATA-POINTER ITEM IS OF
      *>   CLASS POINTER, NOT CLASS OBJECT, SO SR1 ADMITS IT - AND THE
      *>   ASYMMETRY IS THE STANDARD'S OWN: 13.18.22.3 SR4 BARS BOTH
      *>   CLASSES FROM THE *EXTERNAL* CLAUSE ("THE EXTERNAL CLAUSE
      *>   SHALL NOT BE SPECIFIED FOR A DATA ITEM OF CLASS OBJECT OR
      *>   POINTER") WHILE THE BASED RULE NAMES ONLY ONE. BOTH ARE
      *>   SCREENED IN THIS CHANGE SET (COBOL1797 / COBOL1796);
      *>   BEFORE IT, THE RESIDUE DIAGNOSTIC REJECTED ALL THREE SHAPES
      *>   FOR ONE WRONG REASON.
      *>   14.9.3.3 SR1 - ALLOCATE'S ONLY DEMAND ON data-name-1 IS
      *>   "THE DATA ITEM REFERENCED BY data-name-1 SHALL BE DESCRIBED
      *>   WITH THE BASED CLAUSE".
      *>   13.18.60.3 SR14 - THE TWO REACHABLE SPELLINGS: "A USAGE
      *>   CLAUSE WITH THE MESSAGE-TAG, OBJECT REFERENCE, POINTER,
      *>   FUNCTION-POINTER, OR PROGRAM-POINTER PHRASE MAY BE SPECIFIED
      *>   ONLY FOR AN ELEMENTARY DATA ITEM AT LEVEL 1 OR AN ELEMENTARY
      *>   DATA ITEM SUBORDINATE TO A TYPE DECLARATION THAT INCLUDES
      *>   THE STRONG PHRASE". BOTH ARE EXERCISED BELOW; A `05 L USAGE
      *>   POINTER` UNDER AN ORDINARY GROUP IS REJECTED COBOL1724 AT
      *>   THE DECLARATION AND NEVER REACHES STORAGE AT ALL.
      *> THE STORAGE MODEL. A POINTER-CLASS ITEM HOLDS A MANAGED
      *> REFERENCE, WHICH IS NOT A BYTE SEQUENCE, SO IT DOES NOT RIDE
      *> THE SHARED AREA'S BYTES: IT RIDES THE SAME AREA'S MANAGED SLOT
      *> AT THE SAME BYTE OFFSET, AND ITS BYTES THERE ARE RESERVED
      *> PLACEHOLDER POSITIONS. THAT KEEPS 14.9.3.4 GR3 - "THE AMOUNT
      *> OF STORAGE TO BE ALLOCATED IS THE NUMBER OF BYTES REQUIRED TO
      *> HOLD AN ITEM AS DESCRIBED BY data-name-1" - EXACTLY WHAT A
      *> BYTE-ADDRESSED AREA SAYS IT IS. WiseOwl COBOL PINS EVERY
      *> POINTER/PROGRAM-POINTER/OBJECT-REFERENCE ITEM AT 8 BYTES (THE
      *> 64-BIT MANAGED CARRIER; 13.18.60.4 GR23 LEAVES THE SIZE TO THE
      *> IMPLEMENTOR - "EACH IMPLEMENTOR DEFINES THE PRECISE EFFECT OF
      *> THE USAGE POINTER CLAUSE UPON ALIGNMENT, SIZE, REPRESENTATION,
      *> AND RANGE OF VALUES OF THE DATA ITEM IN THE STORAGE OF THE
      *> COMPUTER"), SO ALLOCATE OF THE LEVEL-1 P OBTAINS
      *> AN EIGHT-BYTE CELL. THE WINDOW W PIC X(8) PROVES IT: A SHORTER
      *> CELL WOULD RAISE EC-BOUND-PTR AT THE DEREFERENCE (13.18.5.4
      *> GR4), AND W(8:1) READS THE LAST BYTE P OCCUPIES.
      *> THE RESERVED BYTES ARE READ WITH FUNCTION ORD (15.70.1: "THE
      *> ORDINAL POSITION OF argument-1 IN THE PROGRAM COLLATING
      *> SEQUENCE. THE LOWEST ORDINAL POSITION IS 1", SO ORD IS THE
      *> BYTE VALUE + 1). THEY READ 33 - THE SPACE, 0x20 - BOTH BEFORE
      *> AND AFTER P IS GIVEN A REAL ADDRESS, WHICH IS THE ASSERTION
      *> THAT THE VALUE IS NOT IN THE IMAGE. THE ADDRESS ITSELF IS
      *> PROVED REAL BY DEREFERENCING IT: WS-U, A SECOND BASED ITEM
      *> POINTED AT WHATEVER P HOLDS, READS WS-T'S CONTENT.
      *> GR9 IS OBSERVED WITHOUT THE INITIALIZED PHRASE: "IF THE
      *> INITIALIZED PHRASE IS NOT SPECIFIED AND data-name-1 IS
      *> SPECIFIED, DATA ITEMS OF CLASS OBJECT OR CLASS POINTER IN THE
      *> ALLOCATED STORAGE ARE INITIALIZED TO NULL". P READS NULL
      *> IMMEDIATELY AFTER ITS PLAIN ALLOCATE.
      *> GR4a AND GR4b ARE BOTH OBSERVED AND ARE OBSERVED TO BE THE
      *> SAME STORAGE: THE RETURNING POINTER WS-A ADDRESSES THE CELL P
      *> IS ALSO BOUND TO, AND Q - A SECOND BASED POINTER ITEM SET TO
      *> THAT SAME ADDRESS - SHARES P'S SLOT. SETTING Q TO NULL IS
      *> VISIBLE THROUGH P, WHICH IS WHAT MAKES THE SLOT PART OF THE
      *> STORAGE AREA RATHER THAN OF THE ITEM.
      *> THE STRONG-TYPE SPELLING (SR14'S SECOND ARM) EXERCISES A
      *> POINTER *MEMBER*: GR9 SEEDS IT NULL, IT ROUND-TRIPS A REAL
      *> ADDRESS, AND THE ALPHANUMERIC MEMBER BESIDE IT KEEPS ITS OWN
      *> CONTENT - THE TWO HALVES OF ONE AREA. ITS BYTE QUANTITY IS NOT
      *> SEPARATELY OBSERVABLE HERE AND DELIBERATELY IS NOT ASSERTED: A
      *> BYTE WINDOW OVER A STRONGLY-TYPED RECORD WOULD NEED
      *> `SET ADDRESS OF <UNTYPED> TO <RESTRICTED POINTER>`, WHICH
      *> 14.9.39.3 SR19 FORBIDS ("IF identifier-6 REFERENCES A
      *> RESTRICTED DATA-POINTER, EITHER identifier-5 SHALL REFERENCE A
      *> DATA-POINTER RESTRICTED TO THE SAME TYPE OR data-name-1 SHALL
      *> BE A TYPED ITEM OF THE TYPE TO WHICH identifier-6 IS
      *> RESTRICTED"), AND 8.4.3.11.4 GR2 MAKES `ADDRESS OF R`
      *> RESTRICTED. THE 8-BYTE RESERVATION IS THE SAME ONE LAW THE
      *> LEVEL-1 CASE PINS.
      *> GR7 IS EXERCISED ON THE STRONG RECORD: "IF BOTH THE
      *> INITIALIZED PHRASE AND data-name-1 ARE SPECIFIED, THE
      *> ALLOCATED STORAGE IS INITIALIZED AS IF AN INITIALIZE
      *> data-name-1 WITH FILLER ALL TO VALUE THEN TO DEFAULT STATEMENT
      *> WERE EXECUTED". T-N CARRIES A VALUE AND TAKES IT (ALL TO
      *> VALUE); T-P DOES NOT, SO IT TAKES 14.9.20.4 GR6c's DEFAULT
      *> SENDING-OPERAND FOR ITS CATEGORY, WHICH THAT RULE'S TABLE
      *> GIVES AS "PREDEFINED ADDRESS NULL" FOR DATA-POINTER - AND
      *> 14.9.20.4 SPELLS THE IMPLICIT STATEMENT FOR SUCH A RECEIVER AS
      *> A SET, NOT A MOVE. A POINTER GIVEN A REAL ADDRESS FIRST IS
      *> OBSERVED TO GO BACK TO NULL.
      *> FREE TAKES THE POINTER, NOT THE RECORD (14.9.15.3 SR1 - "THE
      *> DATA ITEM REFERENCED BY data-name-1 SHALL BE OF CATEGORY
      *> DATA-POINTER"), AND RELEASES BOTH HALVES OF THE AREA
      *> (14.9.15.4 GR1a - "THE CONTENTS OF ANY DATA ITEMS LOCATED
      *> WITHIN THE RELEASED STORAGE AREA BECOME UNDEFINED").
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PTR IS TYPEDEF STRONG.
          05 T-P USAGE POINTER.
          05 T-N PIC X(4) VALUE "VVVV".
       01 R TYPE T-PTR BASED.
       01 P USAGE POINTER BASED.
       01 Q USAGE POINTER BASED.
       01 W PIC X(8) BASED.
       01 WN USAGE BINARY-DOUBLE BASED.
       01 WS-I0 USAGE BINARY-DOUBLE.
       01 WS-I1 USAGE BINARY-DOUBLE.
       01 WS-D PIC +9(4).
       01 WS-A USAGE POINTER.
       01 WS-B USAGE POINTER.
       01 WS-T PIC X(4) VALUE "ABCD".
       01 WS-U PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
      *> GR4a + GR4b: ONE ALLOCATE, TWO ADDRESSES, ONE STORAGE.
           ALLOCATE P RETURNING WS-A
           SET ADDRESS OF W TO WS-A
      *> GR9 - the plain ALLOCATE seeds a class-pointer item to null.
           IF P = NULL
              DISPLAY "GR9=NULL"
           ELSE
              DISPLAY "GR9=SET"
           END-IF
      *> GR3's byte quantity: the eight-byte window derefs. kb/Work
      *> PB1071 (it OVERTURNS the earlier pin of PB231's reserved space
      *> fill here): the window's bytes are the pointer's STORAGE IMAGE,
      *> DOC-A.1-216 (docs/CONFORMANCE.md) - the predefined address NULL
      *> is the zero address, a data-pointer is its area's base plus its
      *> displacement as a binary integer (the BINARY-DOUBLE window WN
      *> reads it as that integer) - and it follows the member's value.
      *> The integer's size and representation are the implementor's
      *> (13.18.60.4 GR23), so only the relations the standard fixes are
      *> shown: 14.9.39.4 GR20 - SET UP BY 3 increments the ADDRESS by 3
           IF W = LOW-VALUES
              DISPLAY "PRE=ZERO-ADDRESS"
           ELSE
              DISPLAY "PRE=ADDRESS"
           END-IF
           SET P TO ADDRESS OF WS-T
           IF W = LOW-VALUES
              DISPLAY "POST=ZERO-ADDRESS"
           ELSE
              DISPLAY "POST=ADDRESS"
           END-IF
           SET ADDRESS OF WN TO WS-A
           MOVE WN TO WS-I0
           SET P UP BY 3
           MOVE WN TO WS-I1
           COMPUTE WS-D = WS-I1 - WS-I0
           DISPLAY "STEP=" WS-D
           SET P DOWN BY 3
           MOVE WN TO WS-I1
           IF WS-I1 = WS-I0
              DISPLAY "BACK=SAME"
           ELSE
              DISPLAY "BACK=DIFF"
           END-IF
           SET P TO NULL
           IF W = LOW-VALUES
              DISPLAY "NULLED=ZERO-ADDRESS"
           ELSE
              DISPLAY "NULLED=ADDRESS"
           END-IF
           SET P TO ADDRESS OF WS-T
      *> The slot holds a REAL address - dereference it.
           SET ADDRESS OF WS-U TO P
           DISPLAY "DEREF=[" WS-U "]"
      *> The slot belongs to the AREA: a second based pointer item over
      *> the same cell is the same value, in both directions.
           SET ADDRESS OF Q TO WS-A
           SET WS-B TO Q
           SET ADDRESS OF WS-U TO WS-B
           DISPLAY "ALIAS=[" WS-U "]"
           SET Q TO NULL
           IF P = NULL
              DISPLAY "SHARED=YES"
           ELSE
              DISPLAY "SHARED=NO"
           END-IF
           FREE WS-A
      *> SR14's STRONG arm: a pointer MEMBER beside an alphanumeric one.
           ALLOCATE R
           IF T-P IN R = NULL
              DISPLAY "MGR9=NULL"
           ELSE
              DISPLAY "MGR9=SET"
           END-IF
           MOVE "WXYZ" TO T-N IN R
           SET T-P IN R TO ADDRESS OF WS-T
           SET WS-B TO T-P IN R
           SET ADDRESS OF WS-U TO WS-B
           DISPLAY "MEMBER=[" T-N IN R "] MDEREF=[" WS-U "]"
      *> GR7 - ALL TO VALUE for T-N, THEN TO DEFAULT for T-P, whose
      *> 14.9.20.4 GR6c default is the predefined address NULL.
           INITIALIZE R WITH FILLER ALL TO VALUE THEN TO DEFAULT
           IF T-P IN R = NULL
              DISPLAY "GR7=NULL"
           ELSE
              DISPLAY "GR7=SET"
           END-IF
           DISPLAY "GR7N=[" T-N IN R "]"
           GOBACK.
       END PROGRAM PB231PTRL.
      *>--- test
      *> id: pb153-allocate-restricted-returning-untyped
      *> rules: [SR-14.9.3.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.3.3 SR4 - THE CONVERSE OF SR5, AND A SEPARATE ARM:
      *> "If data-name-2 references a restricted data-pointer,
      *> data-name-1 shall be specified and shall reference a typed
      *> data item, and the data item referenced by data-name-2 shall
      *> be restricted to the type of data-name-1." Here the RETURNING
      *> pointer is restricted to TPT but the based item is untyped,
      *> so the restriction can never be satisfied. A fixture for SR5
      *> alone would leave this direction unproven.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 W PIC X(8) BASED.
       01 P TYPE PTR-T.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE W RETURNING P.
           STOP RUN.
      *>--- test
      *> id: pb153-allocate-strong-group-unrestricted-returning
      *> rules: [SR-14.9.3.3-5]
      *> portable: unverified
      *>---
      *> ISO 14.9.3.3 SR5: "If both data-name-1 and data-name-2 are
      *> specified and data-name-1 references a strongly-typed group
      *> item, the data item referenced by data-name-2 shall be
      *> restricted to the type of data-name-1."
      *> THIS COMPILED CLEAN before kb/Work PB153 - the Annex D.9.2.2
      *> type-safety guarantee was silently defeated, because the
      *> strong-type use-restriction network was built out across
      *> MOVE/CALL/ACCEPT/STRING/REDEFINES/RENAMES/intrinsics and the
      *> POINTER subsystem was never wired into it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V RETURNING P.
           STOP RUN.
