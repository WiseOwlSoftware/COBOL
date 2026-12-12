*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3563_options_initialize_redefined_numeric_leaf
*> rules: [GR-14.6.2.3.2-1, GR-11.9.10.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3563 (review round 2) - ISO 14.6.2.3.2 GR1 (cite.py OK: "the storage allocated for the implied or associated sections is set to the specified-fill-character")
      *> reaches a numeric item that is the canonical member of a REDEFINES class exactly as it reaches any other numeric item (owner decision kb/Work R53).
      *> OPTIONS INITIALIZE WORKING-STORAGE TO X"5A".
      *>   RE-B   PIC 9(3), redefined by RE-B2 -> stores its three storage characters "ZZZ", so it is NOT NUMERIC (8.8.4.4.4 GR3 c: the content is not a valid representation)
      *>   BN-A   PIC 9(4) COMP-5, redefined by BN-B -> two storage bytes X"5A5A" = 23130
      *>   PL-B   PIC 9(3), no REDEFINES (the control that always conformed) -> "ZZZ"
      *> BEFORE: the class member stayed a native long while the emitter seeded the fill string -> error CS0029, legal source failed to compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3563OIR.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RE.
          05 RE-B PIC 9(3).
          05 RE-B2 REDEFINES RE-B PIC 9V99.
       01 BN.
          05 BN-A PIC 9(4) COMP-5.
          05 BN-B REDEFINES BN-A PIC 9(4) COMP-5.
       01 PL.
          05 PL-B PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RE=[" RE "]".
           IF RE-B IS NUMERIC DISPLAY "RE-B NUMERIC" ELSE DISPLAY "RE-B NOT NUMERIC" END-IF.
           DISPLAY "BN=" BN-A " " BN-B.
           DISPLAY "PL=[" PL "]".
           GOBACK.
END PROGRAM PB3563OIR.
*>--- test
*> id: pb6259_options_initialize_alias_index_float
*> rules: [GR-14.6.2.3.2-1, GR-11.9.10.4-5]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB6259 review R1-1/R1-2 - a Tier-A (alias) REDEFINES class keeps its NATIVE field for the canonical item, so
*> OPTIONS INITIALIZE seeds a USAGE INDEX or a USAGE FLOAT-LONG there with the native value, not the image string
*> (ISO 1989:2023 14.6.2.3.2 GR1, 11.9.10.4 GR5). The program must compile and run; the fill X"00" makes the float zero.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6259OIAIF.
OPTIONS.
    INITIALIZE WORKING-STORAGE SECTION TO X"00".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I1 USAGE INDEX.
01 I2 REDEFINES I1 USAGE INDEX.
01 F1 USAGE FLOAT-LONG.
01 F2 REDEFINES F1 USAGE FLOAT-LONG.
PROCEDURE DIVISION.
MAIN-PARA.
    SET I1 TO I2
    DISPLAY "I-OK"
    IF F2 = 0 DISPLAY "F-ZERO" ELSE DISPLAY "F-NONZERO" END-IF
    GOBACK.
END PROGRAM PB6259OIAIF.
*>--- test
*> id: pb6259_options_initialize_index_in_redefined_group
*> rules: [GR-14.6.2.3.2-1, GR-11.9.10.4-5]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB6259 - OPTIONS INITIALIZE reaches a USAGE INDEX item that is a member of a REDEFINES group exactly as it
*> reaches a standalone one. ISO 1989:2023 14.6.2.3.2 GR1 (cite.py OK) - "the storage allocated for the implied or
*> associated sections is set to the specified-fill-character"; 11.9.10.4 GR5 - the character following 'TO' creates the
*> specified-fill-character. A USAGE INDEX item occupies eight storage bytes, so each of the eight takes the fill
*> character, and the byte after it (A) takes it too.
*> OPTIONS INITIALIZE WORKING-STORAGE SECTION TO X"5A" - the fill byte 0x5A is the character 'Z'.
*>   R  PIC X(9), the whole group G (8 index bytes + the 1-byte A) -> [ZZZZZZZZZ]
*>   A  PIC X(1)                                                   -> [Z]
*> BEFORE: the member was seeded with the decimal text of the 64-bit pattern 0x5A5A5A5A5A5A5A5A, so R read 651061555
*> and A read 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6259OIIRG.
OPTIONS.
    INITIALIZE WORKING-STORAGE SECTION TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 IX USAGE INDEX.
   05 A PIC X.
01 R REDEFINES G PIC X(9).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "R=[" R "]"
    DISPLAY "A=[" A "]"
    GOBACK.
END PROGRAM PB6259OIIRG.
*>--- test
*> id: pb6370_options_initialize_alias_nonzero_fill
*> rules: [GR-14.6.2.3.2-1, GR-11.9.10.4-5]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB6370 - OPTIONS INITIALIZE with a NON-ZERO fill reaches the canonical item and its REDEFINES alias alike
*> (ISO 1989:2023 14.6.2.3.2 GRL2.1: the storage of the section is set to the specified-fill-character; 11.9.10.4 GR5: the
*> character following 'TO' creates it). The fill X"01" puts the byte 0x01 in every storage byte, so each item holds the
*> value whose bytes are all 0x01 (a repeated byte reads the same in either byte order):
*>   USAGE INDEX, 8 bytes       0x0101010101010101 = 72340172838076673; I1 and I2 are equal, and I3 (PIC X(8), the same storage) reads 8 bytes 0x01
*>   PIC 9(4) COMP, 2 bytes     0x0101             = 257
*>   PIC 9(9) COMP, 4 bytes     0x01010101         = 16843009
*>   USAGE FLOAT-LONG, 8 bytes  the IEEE binary64 pattern 0x0101010101010101, about 7.7486E-304: not zero, positive, and
*>                              below 1E-300 (a program with no OPTIONS INITIALIZE holds zero in every one).
*> Each is read through the canonical name and through the REDEFINES alias.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6370NZ.
OPTIONS.
    INITIALIZE WORKING-STORAGE SECTION TO X"01".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I1 USAGE INDEX.
01 I2 REDEFINES I1 USAGE INDEX.
01 I3 REDEFINES I1 PIC X(8).
01 F1 USAGE FLOAT-LONG.
01 F2 REDEFINES F1 USAGE FLOAT-LONG.
01 N1 PIC 9(4) COMP.
01 N2 REDEFINES N1 PIC 9(4) COMP.
01 M1 PIC 9(9) COMP.
01 M2 REDEFINES M1 PIC 9(9) COMP.
01 FB USAGE FLOAT-LONG VALUE 1.0E-300.
PROCEDURE DIVISION.
MAIN-PARA.
    IF I1 = I2 AND I3 = ALL X"01" DISPLAY "I-OK" ELSE DISPLAY "I-BAD" END-IF
    IF F1 > 0 AND F1 < FB DISPLAY "F1-OK" ELSE DISPLAY "F1-BAD" END-IF
    IF F2 > 0 AND F2 < FB DISPLAY "F2-OK" ELSE DISPLAY "F2-BAD" END-IF
    DISPLAY "N1=" N1 " N2=" N2
    DISPLAY "M1=" M1 " M2=" M2
    GOBACK.
END PROGRAM PB6370NZ.
*>--- test
*> id: pb6261_options_initialize_redefined_figurative_value
*> rules: [GR-14.6.2.3.2-1, GR-14.6.2.3.2-2]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB6261 (sibling sweep) - the VALUE clause is applied AFTER the OPTIONS INITIALIZE fill, so a VALUE ZERO item
*> holds zero whether or not a REDEFINES aliases its group. ISO 1989:2023 14.6.2.3.2 (cite.py OK): action 1 sets the
*> storage "to the specified-fill-character", then action 2 "The internal data described in the working-storage section
*> and local-storage section is initialized as described in 13.18.63, VALUE clause" - so the VALUE overwrites the fill
*> of every item that has one, and only an item with NO VALUE keeps the fill.
*> OPTIONS INITIALIZE WORKING-STORAGE SECTION TO X"5A" - the fill byte 0x5A is the character 'Z'.
*>   N1  PIC 9(4) VALUE ZERO -> [0000]   (zero, never the fill)
*>   N2  PIC 9(4) COMP-3 VALUE ZERO -> [0000]  (zero)
*>   X1  PIC X(3) VALUE ZERO -> [000]
*>   N4  PIC 9(2), no VALUE  -> [ZZ]     (keeps the fill; the control that always conformed)
*>   R   PIC X(12) is the group's 4 + 3 + 3 + 2 storage bytes; it makes G a REDEFINES class (the character-image lane).
*> BEFORE: the aliased group's numeric member VALUE ZERO read the fill ("ZZZZ" / the fill bytes) where the unaliased one read zero.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6261OIRFV.
OPTIONS.
    INITIALIZE WORKING-STORAGE SECTION TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 N1 PIC 9(4) VALUE ZERO.
   05 N2 PIC 9(4) COMP-3 VALUE ZERO.
   05 X1 PIC X(3) VALUE ZERO.
   05 N4 PIC 9(2).
01 R REDEFINES G PIC X(12).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "N1=[" N1 "]"
    DISPLAY "N2=[" N2 "]"
    DISPLAY "X1=[" X1 "]"
    DISPLAY "N4=[" N4 "]"
    GOBACK.
END PROGRAM PB6261OIRFV.
*>--- test
*> id: pb1133_recursive_container_file_section
*> rules: [GR-14.6.2.3.2-3, GR-14.6.2.3.2-L2.3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1133 - A RECURSIVE PROGRAM THAT CONTAINS PROGRAMS MAY DECLARE A FILE SECTION.
      *>   8.6.4: "Data items and file connectors defined in the working-storage or file section of a source element
      *>     that is not an initial program are static items", so FCONT1133's record area FREC, its FILE STATUS item
      *>     FS and its counter PASSNO are ONE copy each (13.5.4 GR1; last-used on re-activation, 14.6.2.3.3).
      *>   8.4.6.2.2: a file-name described with a GLOBAL clause is a global name, and 13.18.27.4 GR2: every global
      *>     name of a container is
      *>     referenceable in the programs it contains without describing them again - FW1133 (directly contained)
      *>     writes the container's record area and reads the container's FS, FW2 (contained in FW1133, two levels
      *>     out) adds to the container's PASSNO. 12.4.5.8.4 GR1 NOTE 1: the status of an I/O statement on a GLOBAL
      *>     file in a contained program is stored in the file-status item of the program that describes the file.
      *>   Derived trace: pass 1 - OPEN OUTPUT 00; FS is set to ZZ, then FW1133's WRITE must store 00 into the
      *>     container's FS (a store anywhere else would leave ZZ); PASSNO 1, FW2 adds 10 -> 11; CLOSE; OPEN INPUT;
      *>     READ returns the record FW1133 wrote; pass 2 continues from the last-used 11 -> 12 -> 22 and leaves F
      *>     OPEN (an internal connector is last-used too, 14.6.2.3.3). CANCEL (14.9.5 GR9 closes the open internal
      *>     connector; 14.9.5 GR3 + 14.6.2.3.2 case 3 and action 3 put the data in the initial state with the
      *>     connector in no open mode): pass 3 starts from PASSNO 0 -> 1 -> 11, and its OPEN OUTPUT answers 00, which
      *>     it would not (41) on a connector still open.
      *>   Each leg can fail: refused outright, FW1133's WRITE lands in a private record area (READ shows spaces),
      *>     its status lands in a private copy (AFTER shows ZZ), or FW2's ADD does not reach the one PASSNO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1133F.
       PROCEDURE DIVISION.
           CALL "FCONT1133"
           CALL "FCONT1133"
           CANCEL "FCONT1133"
           CALL "FCONT1133"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCONT1133 RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1133f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F GLOBAL.
       01 FREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX GLOBAL.
       01 PASSNO PIC 99 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           ADD 1 TO PASSNO
           OPEN OUTPUT F
           DISPLAY "OPEN " FS
           MOVE "ZZ" TO FS
           CALL "FW1133"
           DISPLAY "AFTER " FS
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "READ " FS " " FREC
           IF PASSNO < 20
               CLOSE F
           ELSE
               DISPLAY "LEFT OPEN"
           END-IF
           DISPLAY "PASS " PASSNO
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FW1133.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO FREC
           WRITE FREC
           DISPLAY "WR " FS
           CALL "FW2"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FW2.
       PROCEDURE DIVISION.
           ADD 10 TO PASSNO
           GOBACK.
       END PROGRAM FW2.
       END PROGRAM FW1133.
       END PROGRAM FCONT1133.
       END PROGRAM PB1133F.
*>--- test
*> id: pb1134_method_local_storage_numeric_fill
*> rules: [GR-14.6.2.3.2-L2.1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1134 - ISO 13.6.4 GR2 (LOCAL-STORAGE is initialized as 11.9.10 says) with 14.6.2.3.2 action 1 and the owner decision kb/Work R53: the OPTIONS INITIALIZE
      *> fill reaches EVERY storage position of the sections it names, numeric items included, in an OO METHOD's LOCAL-STORAGE too (the method's own OPTIONS paragraph is
      *> the clause in force, 11.9.4 GR1).  INITIALIZE LOCAL-STORAGE TO X"41" ("A", ordinal 66 by FUNCTION ORD):
      *>   N   PIC 9(4)           -> DISPLAY storage holds the fill characters -> AAAA
      *>   G   group of GA PIC 9(2) (2 bytes) and GB PIC 9(4) COMP (2 bytes) -> every byte of the group is X"41":  ORD(G(1:1)) = 66, ORD(G(4:1)) = 66 (GB's second byte)
      *>   GA  PIC 9(2)           -> AA
      *> BEFORE: a method's LOCAL-STORAGE numeric items kept their zeros (the bind-time promotion walked only the program's roots), and a method-local GROUP's members were
      *> answered from the physical-field memo the class-level emission built first, so even the elementary root N was filled while G was not.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1134CLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"41".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9(4).
       01 G.
          05 GA PIC 9(2).
          05 GB PIC 9(4) COMP.
       PROCEDURE DIVISION.
           DISPLAY "N=[" N "]".
           DISPLAY "G=" FUNCTION ORD(G(1:1)) " " FUNCTION ORD(G(4:1)).
           DISPLAY "GA=[" GA "]".
       END METHOD M1.
       END OBJECT.
       END CLASS PB1134CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1134M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1134CLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE PB1134CLS.
       PROCEDURE DIVISION.
           INVOKE PB1134CLS "NEW" RETURNING O1
           INVOKE O1 "M1"
           GOBACK.
END PROGRAM PB1134M.
*>--- test
*> id: pb1134_options_initialize_index_and_national
*> rules: [GR-14.6.2.3.2-L2.1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1134 - ISO 14.6.2.3.2 action 1 (cite.py OK: "the storage allocated for the implied or associated sections is set to the specified-fill-character")
      *> with the owner decision kb/Work R53: EVERY storage position of the named sections takes the fill, numeric items included.  OPTIONS INITIALIZE ALL TO X"5A".
      *>   IXA  USAGE INDEX (8 storage bytes, PicInfo.StorageWidth) -> every byte X"5A" -> FUNCTION ORD (ordinal = byte + 1) of byte 1 and byte 8 = 91 91
      *>   IXB  PIC X                                                -> "Z" (X"5A")
      *>   NN   PIC 9(2) USAGE NATIONAL                              -> two national positions, each the fill character "Z" -> ZZ
      *> BEFORE: the INDEX item kept its zero (ORD 1 1) because an INDEX cell had no seed.  The national numeric item is the PB1466 promotion.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1134IX.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9(2) USAGE NATIONAL.
       01 IG.
          05 IXA USAGE INDEX.
          05 IXB PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NN=[" NN "]".
           DISPLAY "IXB=[" IXB "]".
           DISPLAY "IX=" FUNCTION ORD(IG(1:1)) " " FUNCTION ORD(IG(8:1)).
           GOBACK.
END PROGRAM PB1134IX.
*>--- test
*> id: pb1133_recursive_container_dynamic_initial
*> rules: [GR-14.6.2.3.2-L2.7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1133 - THE INITIAL-STATE ACTIONS OF A RECURSIVE PROGRAM THAT CONTAINS PROGRAMS: DYNAMIC-LENGTH ITEMS
      *>   AND THE PROGRAM COLLATING SEQUENCE.
      *>   14.6.2.3.2 action 7: "The length of each dynamic-length elementary item that is specified without a VALUE
      *>     clause is set to zero." - and an item WITH a VALUE returns to that value's length; the same occasions as
      *>     every initial-state action (case 1 first activation, case 3 after a CANCEL of the program or of a
      *>     program that contains it). 14.6.2.3.3: otherwise the static data keeps its last-used state.
      *>   14.6.2.3.2 (action 1-8 lead-in): "Before data is placed in the initial state, the initial alphanumeric and
      *>     national program collating sequences are determined as specified in 12.3.6", so LOW-VALUE in a VALUE clause
      *>     is the FIRST character of the program collating sequence: ALPHABET S1 IS "B" "A" makes it "B"
      *>     (12.3.7.4 GR9), on the first activation and again after the CANCEL.
      *>   11.10.4 GR4: the contained program is recursive too, so its working-storage is static as well.
      *>   Derived trace: call 1 - DL has length 0, DLV 3 (VALUE "abc"), LV is BB; the contained program's IDL length 0.
      *>     The program then sets DL to 5 characters, DLV to 1, LV to ZZ and IDL to 4. Call 2 (last-used) shows 5 1 ZZ
      *>     and 4. CANCEL puts everything back: call 3 shows 0 3 BB and 0 again.
      *>   Each leg can fail: refused outright; a dynamic length kept across the CANCEL; LV shows the plain LOW-VALUE
      *>     character instead of BB (the sequence not determined before the initial state).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1133D.
       PROCEDURE DIVISION.
           CALL "CD1133"
           CALL "CD1133"
           CANCEL "CD1133"
           CALL "CD1133"
           GOBACK.
       END PROGRAM PB1133D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CD1133 RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CD1133 PROGRAM COLLATING SEQUENCE IS S1.
       SPECIAL-NAMES.
           ALPHABET S1 IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DL PIC X DYNAMIC LENGTH.
       01 DLV PIC X DYNAMIC LENGTH VALUE "abc".
       01 LV PIC XX VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           DISPLAY "LEN=" FUNCTION LENGTH (DL) " "
               FUNCTION LENGTH (DLV) " LV=" LV
           MOVE "zzzzz" TO DL
           MOVE "q" TO DLV
           MOVE "ZZ" TO LV
           CALL "CI1133"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CI1133.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDL PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           DISPLAY "I LEN=" FUNCTION LENGTH (IDL)
           MOVE "wwww" TO IDL
           GOBACK.
       END PROGRAM CI1133.
       END PROGRAM CD1133.
