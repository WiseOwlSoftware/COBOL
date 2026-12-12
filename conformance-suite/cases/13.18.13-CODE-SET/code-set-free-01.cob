*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb793_code_set_ebcdic
*> rules: [GR-13.18.13.4-1, GR-13.18.13.4-2, GR-13.18.13.4-3, GR-13.18.13.4-6, DOC-A.1-183]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO 13.18.13.4 GR1 - "The CODE-SET clause identifies alphabets to be used for converting data from
      *> a coded character set on the storage medium to the native character set during input operations,
      *> and from the native character set to the coded character set on the storage medium during output
      *> operations" - and GR6: "a) On input, each coded character from the storage medium is replaced with
      *> its associated native coded character as defined in the alphabet being used. b) On output, each
      *> native coded character in the record is replaced for the storage medium with its associated coded
      *> character as defined in the alphabet being used."
      *>
      *> The alphabet is the EBCDIC code-name (12.3.7.3 SR15 / 12.3.7.4 GR7 i; owner decision kb/Work
      *> PB793), whose correspondence with the native character set is IBM CCSID 37. Before PB793 the only
      *> coded character sets a CODE-SET clause could name here were the ones whose correspondence IS the
      *> identity, and everything else was the documented Annex A A.3 item 27 non-support (COBOL1672).
      *>
      *> EXPECTED VALUES, DERIVED FROM CCSID 37 AND NOTHING ELSE. "AB012" written through CODE-SET IS A-EBC
      *> reaches the medium as X'C1 C2 F0 F1 F2' (A=X'C1', B=X'C2', 0=X'F0', 1=X'F1', 2=X'F2'):
      *>   ROUNDTRIP - reading the same file back through the same clause restores the native characters
      *>     (GR6 a undoes GR6 b), so R2 is "AB012".
      *>   MEDIUM - the same physical file read through FR, a file description with NO CODE-SET clause, is
      *>     13.18.13.4 GR7's default ("If the CODE-SET clause is not specified, the native character set is
      *>     assumed for data on the external media"): the bytes arrive unconverted, and FUNCTION ORD gives
      *>     each one's 1-based native ordinal - 194, 195, 241, 242, 243. THIS LEG IS WHAT MAKES THE
      *>     ROUNDTRIP EVIDENCE: without it, a compiler that converted on NEITHER side would also print
      *>     "AB012" and pass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB793CODESET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "pb793cs.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FR ASSIGN TO "pb793cs.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FE
           CODE-SET IS A-EBC.
       01  RE           PIC X(5).
       FD  FR.
       01  RR           PIC X(5).
       WORKING-STORAGE SECTION.
       01  R2           PIC X(5).
       01  I            PIC 9.
       01  N1           PIC 999.
       01  LINE-OUT     PIC X(20).
       PROCEDURE DIVISION.
           OPEN OUTPUT FE
           MOVE "AB012" TO RE
           WRITE RE
           CLOSE FE
           OPEN INPUT FE
           READ FE INTO R2 END-READ
           CLOSE FE
           DISPLAY "ROUNDTRIP=[" R2 "]"
           OPEN INPUT FR
           READ FR END-READ
           CLOSE FR
           MOVE SPACES TO LINE-OUT
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               COMPUTE N1 = FUNCTION ORD(RR(I:1))
               DISPLAY "MEDIUM-" I "=" N1
           END-PERFORM
           GOBACK.
END PROGRAM PB793CODESET.
*>--- test
*> id: select_when_code_set_rewrite
*> rules: [GR-13.18.13.4-4, GR-13.18.13.4-6, GR-13.18.51.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.13.4 GR4 (ISO/IEC 1989:2002 13.16.13.3 GR4): "If record description entries associated with the file contain a SELECT WHEN
*> clause, a record description entry is selected by evaluation of those SELECT WHEN clauses." §2002:13.16.49.3 GR1 evaluates the clauses "for READ, REWRITE, and WRITE
*> statements associated with that file when a CODE-SET clause or FORMAT clause is specified"; from 2014
*> §2023:13.18.51.4 GR2 gives them effect only for READ statements and the statements with the FILE phrase, so REWRITE REC-A is converted by the entry it names, REC-A, which
*> is also the entry the conditions select (one output at every edition: the edition-dependent selection is witnessed by select_when_record_name_write_by_edition). A file with SELECT WHEN clauses
*> is converted by the alphabet on a REWRITE as on a WRITE. The file is
*> opened I-O (SR9 of 14.9.27.3 forbids that only with a FORMAT clause), its first record is rewritten, and the medium is read through a file
*> description without CODE-SET: the rewritten record holds CCSID 37 codes (C1 C3 C4 F2 F3 = 193 195 196 242 243), and the file reads back through
*> the CODE-SET file as ACD23. Why it can fail: the REWRITE puts the native characters on the medium, a mixed-code file that reads back as other characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWRW23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A-EBC IS EBCDIC.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FE ASSIGN TO "SWRW23.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ES.
    SELECT FR ASSIGN TO "SWRW23.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FE CODE-SET IS A-EBC.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY PIC X.
        88 IS-A VALUE "A".
    05 A-TXT PIC X(4).
01 REC-B SELECT WHEN OTHER.
    05 B-KEY PIC X.
    05 B-TXT PIC X(4).
FD FR.
01 RR PIC X(5).
WORKING-STORAGE SECTION.
01 ES PIC XX.
01 I PIC 9.
01 N1 PIC 999.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT FE.
    MOVE "A" TO A-KEY.
    MOVE "AB01" TO A-TXT.
    WRITE REC-A.
    MOVE "B" TO B-KEY.
    MOVE "EF45" TO B-TXT.
    WRITE REC-B.
    CLOSE FE.
    OPEN I-O FE.
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    MOVE "CD23" TO A-TXT.
    REWRITE REC-A.
    DISPLAY "REWRITE " ES.
    CLOSE FE.
    OPEN INPUT FR.
    READ FR AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
        COMPUTE N1 = FUNCTION ORD(RR(I:1)) - 1
        DISPLAY "MEDIUM " I " " N1
    END-PERFORM.
    CLOSE FR.
    OPEN INPUT FE.
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "FIRST [" REC-A "]".
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "SECOND [" REC-B "]".
    CLOSE FE.
    GOBACK.
END PROGRAM SWRW23.
*>--- test
*> id: select_when_code_set_rewrite_record_name_by_edition
*> rules: [GR-13.18.13.4-4, GR-13.18.51.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> A REWRITE REC-A (record-name-1, no FILE phrase) of a CODE-SET file whose entries carry SELECT WHEN clauses, after the tag of the record has been changed so
*> that the conditions select the OTHER entry. REC-A is five display characters; REC-B is one display character and a four-byte binary item, which the alphabet
*> does not convert (§2023:13.18.13.4 GR4: "each data item described with usage display in the selected record description entry").
*> 2002 (.2002.out): §2002:13.16.49.3 GR1 evaluates the clauses "for READ, REWRITE, and WRITE statements associated with that file when a CODE-SET clause or FORMAT
*> clause is specified", so the REWRITE selects REC-B (tag B) and converts its first byte only: the medium holds C2 (194) and the four bytes as they are, 67 68 50 51 (shown 067 068 050 051).
*> 2014 and 2023 (.out): §2023:13.18.51.4 GR2 gives the clauses no effect for a REWRITE without the FILE phrase (§2014:13.18.51.3 GR2 the same), so the record is the
*> entry the statement names, REC-A, and all five characters are converted: 194 195 196 242 243. Why it can fail: the conditions evaluated at 2014 and after, or not at 2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWRW24.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A-EBC IS EBCDIC.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FE ASSIGN TO "SWRW24.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ES.
    SELECT FR ASSIGN TO "SWRW24.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FE CODE-SET IS A-EBC.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY PIC X.
        88 IS-A VALUE "A".
    05 A-TXT PIC X(4).
01 REC-B SELECT WHEN OTHER.
    05 B-KEY PIC X.
    05 B-BIN PIC 9(8) COMP.
FD FR.
01 RR PIC X(5).
WORKING-STORAGE SECTION.
01 ES PIC XX.
01 I PIC 9.
01 N1 PIC 999.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT FE.
    MOVE "A" TO A-KEY.
    MOVE "AB01" TO A-TXT.
    WRITE REC-A.
    CLOSE FE.
    OPEN I-O FE.
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    MOVE "B" TO A-KEY.
    MOVE "CD23" TO A-TXT.
    REWRITE REC-A.
    DISPLAY "REWRITE " ES.
    CLOSE FE.
    OPEN INPUT FR.
    READ FR AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
        COMPUTE N1 = FUNCTION ORD(RR(I:1)) - 1
        DISPLAY "MEDIUM " I " " N1
    END-PERFORM.
    CLOSE FR.
    GOBACK.
END PROGRAM SWRW24.
*>--- test
*> id: pb110-code-set-locale-alphabet
*> rules: [SR-13.18.13.3-1, SR-13.18.13.3-2, FMT-13.18.13.2]
*> portable: unverified
*>---
      *> ISO 13.18.13.3 SR1 via 12.3.7.4 GR7 Table 6: a LOCALE alphabet defines a collating sequence and NO coded
      *> character set, so CODE-SET cannot name it - COBOL1669 through the ONE resolver (kb/Work PB110).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110CL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET IS LOC.
       01  R1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1219_code_set_record_less_fd
*> rules: [SR-13.18.13.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1219 - ISO 13.18.13.3 SR3: "If there are record description entries associated with the file
      *>   and no SELECT WHEN clauses are specified, either alphabet-name-1 or alphabet-name-2 may be specified,
      *>   but not both; and: a) if alphabet-name-1 is specified, all elementary data items of all record
      *>   description entries associated with the file shall be described as usage display ... b) if
      *>   alphabet-name-2 is specified, all elementary data items of all record description entries ...
      *>   shall be described as usage national".
      *>   cite.py: OK  13.18.13.3 3)  (Syntax rules)
      *> The whole rule has the antecedent "if there are record description entries". An FD with NONE (legal
      *> for a sequential file, 13.4.5.3 SR3, with a RECORD clause) has none, so neither the not-both sentence
      *> nor a) / b) applies, and 13.18.13.4 GR4's second sentence expressly contemplates it: "If there are no
      *> record description entries associated with the file, the record description used for conversion is
      *> the description of the identifier or literal specified in the FROM phrase".
      *>   cite.py: OK  13.18.13.4 4)  (General rules)
      *> The implied record 14.9.30.4 GR6 gives such a file ("one record description entry describing an
      *> alphanumeric group item of the maximum size established by the RECORD clause") is NOT a record
      *> description entry, so FN (BOTH alphabets) and FP (the FOR form) compile and READ ... INTO proceeds;
      *> FM names only alphabet-name-2 and is merely declared. The data is written through FW, whose record
      *> is alphanumeric DISPLAY under alphabet-name-1 (EBCDIC): FN and FP convert each EBCDIC byte back, so
      *> both read AB012 (13.18.13.4 GR1, GR2, GR6 a). Before the fix FN, FP and FM each drew COBOL1672
      *> "the record item 'FILLER' is not usage NATIONAL" about an item the program never wrote.
      *>   cite.py: OK  14.9.30.4 6)  (General rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1219A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET N-U FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "pb1219.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT FN ASSIGN TO "pb1219.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT FP ASSIGN TO "pb1219.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT FM ASSIGN TO "pb1219m.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FW CODE-SET IS A-EBC RECORD CONTAINS 5 CHARACTERS.
       01 WR PIC X(5).
       FD FN CODE-SET IS A-EBC N-U RECORD CONTAINS 5 CHARACTERS.
       FD FP CODE-SET FOR ALPHANUMERIC IS A-EBC FOR NATIONAL IS N-U
              RECORD CONTAINS 5 CHARACTERS.
       FD FM CODE-SET FOR NATIONAL IS N-U RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT FW
           MOVE "AB012" TO WR
           WRITE WR
           CLOSE FW
           OPEN INPUT FN
           READ FN INTO X
           CLOSE FN
           DISPLAY "FN[" X "]"
           MOVE SPACES TO X
           OPEN INPUT FP
           READ FP INTO X
           CLOSE FP
           DISPLAY "FP[" X "]"
           GOBACK.
END PROGRAM PB1219A.
*>--- test
*> id: pb110-code-set-nonidentity
*> rules: [SR-13.18.13.3-3, GR-13.18.13.4-1, FMT-13.18.13.2]
*> portable: unverified
*>---
      *> Annex A.3 item 27: "The CODE-SET clause is dependent upon a device capable of supporting the specified
      *> code." A literal-phrase alphabet's coded character set has remapped ordinals - an on-medium representation
      *> that differs from the native encoding - and this processor documents non-support of alternate device code
      *> sets (CONFORMANCE.md section 2 row 27): COBOL1672, never a silent identity (kb/Work PB110). The identity
      *> sets (NATIVE, STANDARD-1/2, UTF-16) are claimed - golden 2023/pb110_code_set_identity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110CN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET IS REV.
       01  R1 PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: select_when_code_set_both_alphabets
*> rules: [SR-13.18.13.3-3, GR-13.18.13.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.13.3 SR3 (ISO/IEC 1989:2002 13.16.13.2 SR3): "If there are record description entries associated with the file and no SELECT
*> WHEN clauses are specified, either alphabet-name-1 or alphabet-name-2 may be specified, but not both"; with SELECT WHEN clauses the restriction does
*> not apply, and both alphabets are legal: GR4 converts the alphanumeric items of the selected entry by alphabet-name-1 and its national items by
*> alphabet-name-2. The first entry holds alphanumeric items, the second a national one; each record reads back as written.
*> Why it can fail: both names refused as SR3 refuses them for a file without SELECT WHEN clauses.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWBA23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A-EBC IS EBCDIC
    ALPHABET A-NAT FOR NATIONAL IS UTF-16.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FE ASSIGN TO "SWBA23.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FE CODE-SET FOR ALPHANUMERIC IS A-EBC FOR NATIONAL IS A-NAT.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY PIC X.
        88 IS-A VALUE "A".
    05 A-TXT PIC X(4).
01 REC-B SELECT WHEN OTHER.
    05 B-KEY PIC X.
    05 B-NAT PIC N(2).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT FE.
    MOVE "A" TO A-KEY.
    MOVE "AB01" TO A-TXT.
    WRITE REC-A.
    MOVE "B" TO B-KEY.
    MOVE N"xy" TO B-NAT.
    WRITE REC-B.
    CLOSE FE.
    OPEN INPUT FE.
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "FIRST [" REC-A "]".
    READ FE AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "SECOND [" B-KEY "][" B-NAT "]".
    CLOSE FE.
    GOBACK.
END PROGRAM SWBA23.
*>--- test
*> id: select_when_code_set_mixed_usage
*> rules: [SR-13.18.13.3-3, GR-13.18.13.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.13.3 SR3 (ISO/IEC 1989:2002 13.16.13.2 SR3): "If there are record description entries associated with the file and no SELECT
*> WHEN clauses are specified, either alphabet-name-1 or alphabet-name-2 may be specified, but not both; and: a) if alphabet-name-1 is specified,
*> all elementary data items of all record description entries associated with the file shall be described as usage display". With SELECT WHEN clauses
*> the rule does not apply, and GR4 converts "each data item described with usage display in the selected record description entry": the binary
*> item of the first entry is no usage display item and crosses the medium as it is. STANDARD-1 is ISO/IEC 646, the identity over the characters of
*> both records. Why it can fail: the binary item refused at compile time as SR3 would refuse it, or converted as a character.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWCS23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO646 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SWCS23.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS ISO646.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY  PIC X.
        88 IS-A VALUE "A".
    05 A-NUM  PIC S9(4) COMP.
    05 A-TEXT PIC X(3).
01 REC-B SELECT WHEN OTHER.
    05 B-KEY  PIC X.
    05 B-TEXT PIC X(6).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "A" TO A-KEY.
    MOVE 258 TO A-NUM.
    MOVE "XYZ" TO A-TEXT.
    WRITE REC-A.
    MOVE "B" TO B-KEY.
    MOVE "abcdef" TO B-TEXT.
    WRITE REC-B.
    CLOSE F.
    OPEN INPUT F.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF IS-A AND A-NUM = 258 AND A-TEXT = "XYZ"
        DISPLAY "A RESTORED"
    ELSE
        DISPLAY "A WRONG"
    END-IF.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF NOT IS-A AND B-KEY = "B" AND B-TEXT = "abcdef"
        DISPLAY "B RESTORED"
    ELSE
        DISPLAY "B WRONG"
    END-IF.
    CLOSE F.
    GOBACK.
END PROGRAM SWCS23.
