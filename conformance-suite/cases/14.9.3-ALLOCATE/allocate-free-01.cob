*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb151_allocate
*> rules: [GR-14.9.3.4-1, GR-14.9.3.4-2, GR-14.9.3.4-4, GR-14.9.3.4-5]
*> accept: [2023]
*> portable: unverified
*>---
       >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB151AL.
      *> kb/Work PB151 - ISO 14.9.3.4 per leg: GR1 rounds a NATIVE-FLOAT
      *> request UP on the double (COMP-2 2.5 -> a 3-character cell; the
      *> old (long)(double) truncated to 2 and the MOVE below would trip
      *> Deref's EC-BOUND-PTR); GR5 - a 21-digit request is NOT AVAILABLE:
      *> NULL + nonfatal EC-STORAGE-NOT-AVAIL (the old path wrapped it
      *> into a small VALID cell or threw OverflowException); GR2 - zero
      *> is NULL with NO exception; and 14.9.39 F10 GR19 - SET P UP BY a
      *> fractional float amount is unsuccessful with P UNCHANGED (the
      *> old truncation displaced by 1).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE COMP-2 VALUE 2.5.
       01 FH USAGE COMP-2 VALUE 1.5.
       01 P USAGE POINTER.
       01 B3 PIC X(3) BASED.
       01 N20 PIC 9(21) VALUE 100000000000000000000.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE F CHARACTERS RETURNING P
           SET ADDRESS OF B3 TO P
           MOVE "ABC" TO B3
           DISPLAY "CEIL=" B3
           SET P UP BY FH
           SET ADDRESS OF B3 TO P
           DISPLAY "GR19=" B3
           ALLOCATE N20 CHARACTERS RETURNING P
           IF P = NULL
               DISPLAY "HUGE=NULL " FUNCTION EXCEPTION-STATUS(1:20)
           END-IF
           ALLOCATE 0 CHARACTERS RETURNING P
           IF P = NULL DISPLAY "ZERO=NULL" END-IF
           GOBACK.
END PROGRAM PB151AL.
*>--- test
*> id: pointer_alloc
*> rules: [GR-14.9.3.4-3, GR-14.9.3.4-4, FMT-14.9.3.2, SR-14.9.3.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.3 (ALLOCATE) / §2023:14.9.15 (FREE) — dynamic storage as managed ManagedPointers (COBOL-2002).
      *>   ALLOCATE based-item        — obtain storage sized for the BASED item; set its data-address pointer.
      *>   ALLOCATE n CHARACTERS ...  — obtain n bytes; RETURNING gives the pointer.
      *>   FREE p                     — release the storage; set the pointer to NULL (the GC reclaims the bytes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRALLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P  USAGE POINTER.
       01 B  PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN.
      *> Form 2: allocate storage for the BASED item B (5 bytes); B now has its own storage.
           ALLOCATE B.
           MOVE "HELLO" TO B.
           DISPLAY "B=" B.
      *> Form 1: allocate 5 bytes, return pointer P; rebase B onto it; write+read through it.
           ALLOCATE 5 CHARACTERS RETURNING P.
           SET ADDRESS OF B TO P.
           MOVE "WORLD" TO B.
           DISPLAY "B2=" B.
      *> FREE the pointer -> NULL.
           FREE P.
           IF P = NULL THEN DISPLAY "FREED=YES" ELSE DISPLAY "FREED=NO".
           GOBACK.
END PROGRAM PTRALLOC.
*>--- test
*> id: pb231_based_bit_leaf
*> rules: [GR-14.9.3.4-3, GR-14.9.3.4-4, GR-14.9.3.4-7]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231BITL.
      *> kb/Work PB231 - A BASED RECORD WITH A USAGE BIT LEAF IS
      *> ORDINARY, CELL-BACKED STORAGE. IT RETIRES HALF THE BOUNDARY
      *> conformance:negative/pb164-based-national-leaf PINS, THE SAME
      *> WAY 2023/stepd_based_comp_leaf RETIRED pb151-based-comp-leaf:
      *> THE BIND-TIME COBOL1695 WAS REJECTING LEGAL COBOL.
      *> THE DERIVATION IS ONE-DIRECTIONAL AND USES NO ORACLE:
      *>   13.18.5.3 SR1/SR2 - THE ONLY RESTRICTIONS ON THE SUBJECT OF
      *>   A BASED ENTRY ARE "THE SUBJECT OF THE ENTRY SHALL NOT BE OF
      *>   CLASS OBJECT" AND "SHALL NOT BE A DYNAMIC-LENGTH ELEMENTARY
      *>   ITEM OR A VARIABLE-LENGTH GROUP". A GROUP WITH A USAGE BIT
      *>   LEAF IS NEITHER (ITS CLASS IS BOOLEAN, NOT OBJECT), AND NO
      *>   SYNTAX RULE ANYWHERE CONDITIONS BASED ON A SUBORDINATE'S
      *>   USAGE. 14.9.3.3 SR1 - ALLOCATE'S ONLY DEMAND ON data-name-1
      *>   IS "THE DATA ITEM REFERENCED BY data-name-1 SHALL BE
      *>   DESCRIBED WITH THE BASED CLAUSE".
      *> THE BYTE QUANTITY (14.9.3.4 GR3 - "THE NUMBER OF BYTES
      *> REQUIRED TO HOLD AN ITEM AS DESCRIBED BY data-name-1") IS THE
      *> 8.5.1.6.3 CURSOR, NOT A CHARACTER SUM. 13.18.60.4 GR5: "THE
      *> USAGE BIT CLAUSE SPECIFIES THAT BITS SHALL BE USED TO
      *> REPRESENT A BOOLEAN DATA ITEM". 8.5.1.6.3 THEN LAYS R OUT:
      *>   R-B1 PIC 1(4) BIT  -> BYTE 0, BITS 0-3 (THE FIRST BIT
      *>        POSITION OF THE FIRST AVAILABLE BYTE)
      *>   R-B2 PIC 1(4) BIT  -> BYTE 0, BITS 4-7 ("AN ELEMENTARY BIT
      *>        DATA ITEM IMMEDIATELY FOLLOWING AN ELEMENTARY BIT DATA
      *>        ITEM ... OF THE SAME LEVEL" TAKES THE NEXT BIT
      *>        POSITION - THE TWO RUNS SHARE ONE BYTE)
      *>   R-B3 PIC 1(8) BIT  -> BYTE 1, BITS 0-7 (SAME RULE)
      *>   R-X  PIC X(2)      -> BYTES 2-3 ("ALIGNMENT OF ALL OTHER BIT
      *>        DATA ITEMS ... IS AT THE FIRST BIT POSITION OF THE
      *>        FIRST AVAILABLE BYTE" - THE RUN ENDED ON A BYTE EDGE)
      *> SO GR3'S QUANTITY IS 4 BYTES, NOT THE 1+1+1+2 = 5 A CHARACTER
      *> SUM WOULD GIVE. THE WINDOW RB PIC X(4) PROVES IT: A SHORTER
      *> CELL WOULD RAISE EC-BOUND-PTR AT THE DEREFERENCE (13.18.5.4
      *> GR4), AND RB(4:1) READS THE LAST BYTE R OCCUPIES.
      *> GR4a AND GR4b ARE BOTH OBSERVED AND ARE OBSERVED TO BE THE
      *> SAME STORAGE: "a) IF THE RETURNING PHRASE IS SPECIFIED, THE
      *> DATA ITEM REFERENCED BY data-name-2 IS SET TO THE ADDRESS OF
      *> THAT STORAGE, b) IF data-name-1 IS SPECIFIED, THE ADDRESS OF
      *> THE BASED DATA ITEM REFERENCED BY data-name-1 IS SET TO THE
      *> ADDRESS OF THAT STORAGE" - R IS WRITTEN THROUGH ITS OWN
      *> IMPLICIT POINTER AND READ BACK THROUGH WS-P'S WINDOW.
      *> THE BYTES ARE READ WITH FUNCTION ORD, NEVER A SELF-INVERSE
      *> ROUND TRIP (15.70.1: "THE ORDINAL POSITION OF argument-1 IN
      *> THE PROGRAM COLLATING SEQUENCE. THE LOWEST ORDINAL POSITION IS
      *> 1", SO ORD IS THE BYTE VALUE + 1):
      *>   B"0100" | B"0001" = 01000001 = 0x41 =  65 -> ORD  66
      *>   B"01000010"       = 01000010 = 0x42 =  66 -> ORD  67
      *>   "Y"               =            0x59 =  89 -> ORD  90
      *>   "Z"               =            0x5A =  90 -> ORD  91
      *> THE BYTE->BIT DIRECTION THEN PROVES THE CODEC IS AN INVOLUTION
      *> (THE R40 SIGN-LANE LESSON): BYTES WRITTEN THROUGH THE X VIEW
      *> WITH FUNCTION CHAR (15.15.1 - THE INVERSE OF ORD) READ BACK AS
      *> THE BOOLEAN POSITIONS THEY ENCODE - CHAR(256) IS 0xFF, WHOSE
      *> EIGHT BITS SPLIT 1111/1111 ACROSS R-B1/R-B2, AND CHAR(1) IS
      *> 0x00, WHOSE EIGHT BITS ARE R-B3'S 00000000.
      *> GR7 IS EXERCISED ON THE SECOND RECORD: "IF BOTH THE
      *> INITIALIZED PHRASE AND data-name-1 ARE SPECIFIED, THE
      *> ALLOCATED STORAGE IS INITIALIZED AS IF AN INITIALIZE
      *> data-name-1 WITH FILLER ALL TO VALUE THEN TO DEFAULT STATEMENT
      *> WERE EXECUTED". S-B CARRIES A VALUE AND TAKES IT (ALL TO
      *> VALUE); THE FILLER BIT RUN AND S-N DO NOT, SO THEY TAKE
      *> 14.9.20.4 GR6c's DEFAULT SENDING-OPERAND FOR THEIR CATEGORY -
      *> BOOLEAN TAKES "FIGURATIVE CONSTANT ZEROES" (SO 0000, NOT
      *> SPACES), NUMERIC TAKES ZERO - AND WITH FILLER MEANS THE FILLER
      *> RUN IS INCLUDED RATHER THAN SKIPPED.
      *> FREE TAKES THE POINTER, NOT THE RECORD (14.9.15.3 SR1).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R BASED.
          05 R-B1 PIC 1(4) USAGE BIT.
          05 R-B2 PIC 1(4) USAGE BIT.
          05 R-B3 PIC 1(8) USAGE BIT.
          05 R-X  PIC X(2).
       01 RB PIC X(4) BASED.
       01 S BASED.
          05 S-B   PIC 1(8) USAGE BIT VALUE B"10110011".
          05 FILLER PIC 1(4) USAGE BIT.
          05 S-N   PIC 9(3).
          05 S-X   PIC X(3) VALUE "HI!".
       01 SB PIC X(8) BASED.
       01 WS-P USAGE POINTER.
       01 WS-Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
      *> GR4a + GR4b: ONE ALLOCATE, TWO ADDRESSES, ONE STORAGE.
           ALLOCATE R RETURNING WS-P
           SET ADDRESS OF RB TO WS-P
      *> Written through R's own implicit pointer (GR4b) ...
           MOVE B"0100" TO R-B1
           MOVE B"0001" TO R-B2
           MOVE B"01000010" TO R-B3
           MOVE "YZ" TO R-X
           DISPLAY "B1=[" R-B1 "] B2=[" R-B2 "] B3=[" R-B3 "]"
      *> ... and read back through the RETURNING pointer's window (GR4a).
           DISPLAY "ORD=" FUNCTION ORD(RB(1:1)) " "
               FUNCTION ORD(RB(2:1)) " " FUNCTION ORD(RB(3:1)) " "
               FUNCTION ORD(RB(4:1))
           DISPLAY "TAIL=[" RB(3:2) "]"
      *> The byte->bit direction (the involution).
           MOVE FUNCTION CHAR(256) TO RB(1:1)
           MOVE FUNCTION CHAR(1) TO RB(2:1)
           DISPLAY "B1=[" R-B1 "] B2=[" R-B2 "] B3=[" R-B3 "]"
           FREE WS-P
      *> GR7 over a record whose leaves include a bit run and a FILLER
      *> bit run: ALL TO VALUE, THEN TO DEFAULT, WITH FILLER.
           ALLOCATE S INITIALIZED RETURNING WS-Q
           SET ADDRESS OF SB TO WS-Q
           DISPLAY "S-B=[" S-B "] S-N=" S-N " S-X=[" S-X "]"
      *> THE FILLER BIT RUN IS UNREFERENCEABLE BY NAME, SO "WITH
      *> FILLER" IS OBSERVED THROUGH THE BYTE WINDOW INSTEAD - BYTE 1
      *> HOLDS ITS FOUR ZERO BITS PLUS THE FOUR IMPLICIT FILLER BITS
      *> 8.5.1.6.3 GENERATES TO ADVANCE S-N TO A BYTE BOUNDARY, SO IT
      *> IS 0x00 AND ITS ORD IS 1. WITHOUT "WITH FILLER" THE RUN WOULD
      *> HAVE BEEN SKIPPED AND THE BYTE LEFT AT THE UNDEFINED FILL.
      *> BYTE 0 IS S-B'S VALUE: B"10110011" = 0xB3 = 179 -> ORD 180.
           DISPLAY "SORD=" FUNCTION ORD(SB(1:1)) " "
               FUNCTION ORD(SB(2:1))
           DISPLAY "SREST=[" SB(3:6) "]"
           FREE WS-Q
           GOBACK.
END PROGRAM PB231BITL.
*>--- test
*> id: pb231_based_national_leaf
*> rules: [GR-14.9.3.4-3, GR-14.9.3.4-4, GR-14.9.3.4-7]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB231NATL.
      *> kb/Work PB231 - A BASED RECORD WITH A NATIONAL LEAF IS
      *> ORDINARY, CELL-BACKED STORAGE. IT RETIRES THE SECOND OF THE
      *> THREE BOUNDARIES conformance:negative/pb164-based-national-leaf
      *> PINNED (THE FIRST WAS THE USAGE BIT ONE,
      *> conformance:cases/14.9.3-ALLOCATE/pb231_based_bit_leaf; ONLY THE POINTER-CLASS
      *> LEAF IS LEFT), THE SAME WAY 2023/stepd_based_comp_leaf RETIRED
      *> pb151-based-comp-leaf: THE BIND-TIME COBOL1695 WAS
      *> REJECTING LEGAL COBOL.
      *> THE DERIVATION IS ONE-DIRECTIONAL AND USES NO ORACLE:
      *>   13.18.5.3 SR1/SR2 - THE ONLY RESTRICTIONS ON THE SUBJECT OF
      *>   A BASED ENTRY ARE "THE SUBJECT OF THE ENTRY SHALL NOT BE OF
      *>   CLASS OBJECT" AND "SHALL NOT BE A DYNAMIC-LENGTH ELEMENTARY
      *>   ITEM OR A VARIABLE-LENGTH GROUP". A GROUP WITH A NATIONAL
      *>   LEAF IS NEITHER (ITS CLASS IS NATIONAL, NOT OBJECT), AND NO
      *>   SYNTAX RULE ANYWHERE CONDITIONS BASED ON A SUBORDINATE'S
      *>   USAGE. 14.9.3.3 SR1 - ALLOCATE'S ONLY DEMAND ON data-name-1
      *>   IS "THE DATA ITEM REFERENCED BY data-name-1 SHALL BE
      *>   DESCRIBED WITH THE BASED CLAUSE".
      *> THE BYTE QUANTITY (14.9.3.4 GR3 - "THE AMOUNT OF STORAGE TO BE
      *> ALLOCATED IS THE NUMBER OF BYTES REQUIRED TO HOLD AN ITEM AS
      *> DESCRIBED BY data-name-1") IS A BYTE SUM, NOT A CHARACTER-
      *> POSITION SUM. 13.18.60.4 GR8 LEAVES THE NATIONAL SIZE TO THE
      *> IMPLEMENTOR - "NATIONAL CHARACTERS SHALL BE REPRESENTED IN THE
      *> STORAGE OF THE COMPUTER AS CHARACTERS OF A UNIFORM SIZE EQUAL
      *> TO OR A MULTIPLE OF THE SIZE OF CHARACTERS IN THE COMPUTER'S
      *> ALPHANUMERIC CHARACTER SET. EACH IMPLEMENTOR SHALL SPECIFY THE
      *> SIZE AND REPRESENTATION OF CHARACTERS STORED FOR USAGE
      *> NATIONAL" - AND WiseOwl COBOL PINS TWO BYTES, UTF-16BE
      *> (DETERMINATION D-N1; CONFORMANCE.md ITEMS 33/188; THE SAME
      *> SERIALIZATION FUNCTION BYTE-LENGTH AND CONVERT'S RAW-STORAGE
      *> CHANNEL ALREADY ANSWER WITH). SO R IS LAID OUT:
      *>   R-N PIC N(3) -> BYTES 0-5 (THREE UTF-16BE PAIRS)
      *>   R-X PIC X(2) -> BYTES 6-7 (13.18.60.4 GR7, ONE BYTE EACH)
      *> GR3'S QUANTITY IS 8 BYTES, NOT THE 3+2 = 5 A CHARACTER-
      *> POSITION SUM WOULD GIVE. THE WINDOW RB PIC X(8) PROVES IT: A
      *> SHORTER CELL WOULD RAISE EC-BOUND-PTR AT THE DEREFERENCE
      *> (13.18.5.4 GR4), AND RB(8:1) READS THE LAST BYTE R OCCUPIES.
      *> GR4a AND GR4b ARE BOTH OBSERVED AND ARE OBSERVED TO BE THE
      *> SAME STORAGE: "a) IF THE RETURNING PHRASE IS SPECIFIED, THE
      *> DATA ITEM REFERENCED BY data-name-2 IS SET TO THE ADDRESS OF
      *> THAT STORAGE, b) IF data-name-1 IS SPECIFIED, THE ADDRESS OF
      *> THE BASED DATA ITEM REFERENCED BY data-name-1 IS SET TO THE
      *> ADDRESS OF THAT STORAGE" - R IS WRITTEN THROUGH ITS OWN
      *> IMPLICIT POINTER AND READ BACK THROUGH WS-P'S WINDOW.
      *> THE BYTES ARE READ WITH FUNCTION ORD, NEVER A SELF-INVERSE
      *> ROUND TRIP (15.70.1: "THE ORDINAL POSITION OF argument-1 IN
      *> THE PROGRAM COLLATING SEQUENCE. THE LOWEST ORDINAL POSITION IS
      *> 1", SO ORD IS THE BYTE VALUE + 1). N"ABC" IS U+0041 U+0042
      *> U+0043, SO THE PAIRS ARE 00 41 / 00 42 / 00 43 AND "YZ" IS
      *> 59 5A:
      *>   BYTE 0 = 0x00 =   0 -> ORD   1   (A, HIGH-ORDER FIRST)
      *>   BYTE 1 = 0x41 =  65 -> ORD  66   (A, LOW-ORDER)
      *>   BYTE 2 = 0x00 =   0 -> ORD   1   (B, HIGH-ORDER)
      *>   BYTE 3 = 0x42 =  66 -> ORD  67   (B, LOW-ORDER)
      *>   BYTE 6 = 0x59 =  89 -> ORD  90   ("Y")
      *>   BYTE 7 = 0x5A =  90 -> ORD  91   ("Z")
      *> THE HIGH-ORDER-FIRST ORDER IS ITSELF THE ASSERTION: A LITTLE-
      *> ENDIAN PAIR WOULD READ 66 1 67 1.
      *> THE BYTE->NATIONAL DIRECTION THEN PROVES THE CODEC IS AN
      *> INVOLUTION (THE R40 SIGN-LANE LESSON): BYTES WRITTEN THROUGH
      *> THE X VIEW WITH FUNCTION CHAR (15.15.1 - THE INVERSE OF ORD)
      *> READ BACK AS THE NATIONAL CHARACTER THEY ENCODE. CHAR(1) IS
      *> 0x00 AND CHAR(70) IS 0x45, SO PAIR 3 BECOMES U+0045 = "E" AND
      *> R-N READS "ABE".
      *> GR7 IS EXERCISED ON THE SECOND RECORD: "IF BOTH THE
      *> INITIALIZED PHRASE AND data-name-1 ARE SPECIFIED, THE
      *> ALLOCATED STORAGE IS INITIALIZED AS IF AN INITIALIZE
      *> data-name-1 WITH FILLER ALL TO VALUE THEN TO DEFAULT STATEMENT
      *> WERE EXECUTED". S-N CARRIES A VALUE AND TAKES IT (ALL TO
      *> VALUE); THE FILLER NATIONAL POSITION AND S-D DO NOT, SO THEY
      *> TAKE 14.9.20.4 GR6c's DEFAULT SENDING-OPERAND FOR THEIR
      *> CATEGORY - NATIONAL TAKES "FIGURATIVE CONSTANT NATIONAL
      *> SPACES", NUMERIC TAKES ZERO - AND WITH FILLER MEANS THE FILLER
      *> POSITION IS INCLUDED RATHER THAN SKIPPED. S IS 2*2 + 2*1 + 3 +
      *> 2 = 11 BYTES WHERE A CHARACTER-POSITION SUM SAYS 8, AND
      *> SB PIC X(11) READS ALL OF IT:
      *>   BYTE 0 = 0x00 -> ORD   1  ( "A" HIGH )
      *>   BYTE 1 = 0x41 -> ORD  66  ( "A" LOW  )
      *>   BYTE 4 = 0x00 -> ORD   1  ( FILLER NATIONAL SPACE, HIGH )
      *>   BYTE 5 = 0x20 -> ORD  33  ( FILLER NATIONAL SPACE, LOW  )
      *>   BYTE 6 = 0x30 -> ORD  49  ( S-D'S FIRST ZONED "0"       )
      *>   BYTE 10 = 0x49 -> ORD  74 ( "I" OF "HI" - THE LAST BYTE )
      *> WITHOUT "WITH FILLER" BYTES 4-5 WOULD HAVE BEEN LEFT AT THE
      *> UNDEFINED FILL.
      *> FREE TAKES THE POINTER, NOT THE RECORD (14.9.15.3 SR1).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R BASED.
          05 R-N PIC N(3).
          05 R-X PIC X(2).
       01 RB PIC X(8) BASED.
       01 S BASED.
          05 S-N   PIC N(2) VALUE N"AB".
          05 FILLER PIC N(1).
          05 S-D   PIC 9(3).
          05 S-X   PIC X(2) VALUE "HI".
       01 SB PIC X(11) BASED.
       01 WS-P USAGE POINTER.
       01 WS-Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
      *> GR4a + GR4b: ONE ALLOCATE, TWO ADDRESSES, ONE STORAGE.
           ALLOCATE R RETURNING WS-P
           SET ADDRESS OF RB TO WS-P
      *> Written through R's own implicit pointer (GR4b) ...
           MOVE N"ABC" TO R-N
           MOVE "YZ" TO R-X
           DISPLAY "N=[" R-N "] X=[" R-X "]"
      *> ... and read back through the RETURNING pointer's window (GR4a).
           DISPLAY "ORD=" FUNCTION ORD(RB(1:1)) " "
               FUNCTION ORD(RB(2:1)) " " FUNCTION ORD(RB(3:1)) " "
               FUNCTION ORD(RB(4:1)) " " FUNCTION ORD(RB(7:1)) " "
               FUNCTION ORD(RB(8:1))
           DISPLAY "TAIL=[" RB(7:2) "]"
      *> The byte->national direction (the involution).
           MOVE FUNCTION CHAR(1) TO RB(5:1)
           MOVE FUNCTION CHAR(70) TO RB(6:1)
           DISPLAY "N=[" R-N "]"
           FREE WS-P
      *> GR7 over a record whose leaves include a national FILLER:
      *> ALL TO VALUE, THEN TO DEFAULT, WITH FILLER.
           ALLOCATE S INITIALIZED RETURNING WS-Q
           SET ADDRESS OF SB TO WS-Q
           DISPLAY "S-N=[" S-N "] S-D=" S-D " S-X=[" S-X "]"
           DISPLAY "SORD=" FUNCTION ORD(SB(1:1)) " "
               FUNCTION ORD(SB(2:1)) " " FUNCTION ORD(SB(5:1)) " "
               FUNCTION ORD(SB(6:1)) " " FUNCTION ORD(SB(7:1)) " "
               FUNCTION ORD(SB(11:1))
           FREE WS-Q
           GOBACK.
END PROGRAM PB231NATL.
*>--- test
*> id: allocate_initialized
*> rules: [GR-14.9.3.4-4, GR-14.9.3.4-6, GR-14.9.3.4-7, GR-14.9.3.4-10, FMT-14.9.3.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.3 — ALLOCATE … INITIALIZED (COBOL-2002).
      *>   GR7 (based form): the allocated storage is initialized "as if an INITIALIZE data-name-1
      *>        WITH FILLER ALL TO VALUE THEN TO DEFAULT statement were executed" — VALUE clauses win,
      *>        then numeric/numeric-edited items get ZERO (the EDITED zero through MOVE editing),
      *>        character items get SPACES; FILLER items are included (WITH FILLER).
      *>   GR4a: with data-name-1 AND RETURNING, the pointer also receives the address.
      *>   GR6 (CHARACTERS form): INITIALIZED = all bytes binary zeros.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCINIP10AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P   USAGE POINTER.
       01 P2  USAGE POINTER.
       01 G   BASED.
          05 G-ID   PIC X(4) VALUE "AB12".
          05 G-CNT  PIC 9(3) VALUE 7.
          05 FILLER PIC X(3).
          05 G-AMT  PIC 9(4).
          05 G-TXT  PIC X(5).
          05 G-ED   PIC Z9.
       01 W   PIC X(10) BASED.
       01 Z   PIC X(6) BASED.
       PROCEDURE DIVISION.
       MAIN.
      *> GR7 + GR4a: VALUE-carrying members take their VALUE (ALL TO VALUE); the rest default
      *> (THEN TO DEFAULT) — numerics to ZERO, the edited member to the EDITED zero, X to SPACES.
           ALLOCATE G INITIALIZED RETURNING P.
           DISPLAY "ID=[" G-ID "]".
           DISPLAY "CNT=" G-CNT.
           DISPLAY "AMT=" G-AMT.
           DISPLAY "TXT=[" G-TXT "]".
           DISPLAY "ED=[" G-ED "]".
      *> GR4a witness: P addresses the SAME initialized storage — window its first 10 characters
      *> ("AB12" + "007" + the WITH-FILLER spaces) through a second based item.
           SET ADDRESS OF W TO P.
           DISPLAY "W=[" W "]".
      *> GR7 on an elementary based item: no VALUE -> THEN TO DEFAULT -> SPACES.
           ALLOCATE W INITIALIZED.
           DISPLAY "WS=[" W "]".
      *> GR6: ALLOCATE n CHARACTERS INITIALIZED -> binary zeros (LOW-VALUE), observed through Z.
           ALLOCATE 6 CHARACTERS INITIALIZED RETURNING P2.
           SET ADDRESS OF Z TO P2.
           IF Z = LOW-VALUE THEN DISPLAY "ZEROS=YES" ELSE DISPLAY "ZEROS=NO".
           FREE P P2.
           IF P = NULL AND P2 = NULL THEN DISPLAY "FREED=YES" ELSE DISPLAY "FREED=NO".
           GOBACK.
END PROGRAM ALLOCINIP10AL.
*>--- test
*> id: pb151_options_fill
*> rules: [GR-14.9.3.4-8, GR-14.9.3.4-9]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB151OF.
       OPTIONS.
           INITIALIZE ALL TO X"51".
      *> The fill literal is X"51" (= 'Q') and NOT "Q": 11.9.10.3 SR1 says
      *> "literal-1 shall specify a one-byte hexadecimal-alphanumeric
      *> literal", and "hexadecimal-alphanumeric" is 8.3.3.2.2's FORMAT 2
      *> (X"nn"), not loose wording for "any short quoted literal". This
      *> golden shipped with the format-1 spelling, which is nonconforming
      *> source; kb/Work PB152 landed the SR1 screen (COBOL1727) and
      *> repaired it. 0x51 IS 'Q', so FILL=QQQ is unchanged byte for byte.
      *> kb/Work PB151 - ISO 14.9.3.4 GR8: with no INITIALIZED phrase the
      *> allocated content "depends on the INITIALIZE clause of the
      *> OPTIONS paragraph. If it is specified, the content is that of
      *> the specified-fill-character" - the clause previously had ZERO
      *> consumers and every allocation space-filled. The INITIALIZED
      *> phrase still wins with binary zeros (GR6), pinned by the
      *> low-value comparison leg.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 B3 PIC X(3) BASED.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE 3 CHARACTERS RETURNING P
           SET ADDRESS OF B3 TO P
           DISPLAY "FILL=" B3
           ALLOCATE 3 CHARACTERS INITIALIZED RETURNING P
           SET ADDRESS OF B3 TO P
           IF B3 = LOW-VALUES DISPLAY "INIT=ZEROS" END-IF
           GOBACK.
END PROGRAM PB151OF.
*>--- test
*> id: allocate-non-based
*> rules: [SR-14.9.3.3-1, FMT-14.9.3.2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE W RETURNING P.
    STOP RUN.
*>--- test
*> id: l1-allocate-returning-numeric
*> rules: [SR-14.9.3.3-3]
*> portable: unverified
*>---
*> ISO 14.9.3.3 SR3 - "Data-name-2 shall reference a data item of category data-pointer."  FORMAT-1 arm
*> (ALLOCATE arithmetic-expression-1 CHARACTERS ... RETURNING data-name-2, 14.9.3.2): the RETURNING receiver
*> here is category NUMERIC, and 13.18.60.4 GR23 makes category data-pointer the property of a USAGE POINTER
*> entry - "A data description entry that specifies the USAGE POINTER clause specifies a data-pointer data
*> item" - so L1N cannot satisfy SR3 and the statement is not a conforming ALLOCATE.  SR2 is satisfied (the
*> RETURNING phrase IS specified, as CHARACTERS requires), so this fixture isolates SR3 alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. L1ALC01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1N PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    ALLOCATE 10 CHARACTERS RETURNING L1N.
    STOP RUN.
