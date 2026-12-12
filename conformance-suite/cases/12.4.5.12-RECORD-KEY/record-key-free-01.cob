*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb354-record-key-occurs
*> rules: [SR-12.4.5.12.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR1 - "Data-name-1 and data-name-2 shall not be subject to any OCCURS
*> clauses", the RECORD KEY twin of 12.4.5.13.3 SR1. Swept in with the RELATIVE KEY member: all three
*> key clauses state the same ban and only one of the three had a site.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354KYOC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p354kyoc.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KG.
      10 IX-KEY PIC X(3) OCCURS 2 TIMES.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    READ IXF NEXT AT END CONTINUE END-READ
    STOP RUN.
*>--- test
*> id: pb699-record-key-occurs-entry-only
*> rules: [SR-12.4.5.12.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR1 - "Data-name-1 and data-name-2 shall not be subject to any OCCURS
*> clauses." THE DISCRIMINATOR against pb354-record-key-occurs: that program contains a READ, and the
*> rule used to be screened by the first KEYED VERB naming the file. This one only OPENs and CLOSEs,
*> so before kb/Work PB699 it compiled with zero diagnostics. The rule is a syntax rule of the FILE
*> CONTROL ENTRY: the entry violates it whether or not a statement references the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699RKO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699rko.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KG.
      10 IX-KEY PIC X(3) OCCURS 2 TIMES.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb699-record-key-outside-record
*> rules: [SR-12.4.5.12.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR2 - "Data-name-1 and data-name-2 shall reference a data item of
*> category alphanumeric or category national within a record description entry associated with the
*> file-name specified in this file control entry." data-name-1 here is a WORKING-STORAGE item, so
*> the record has no key positions at all. Before kb/Work PB699 this compiled clean and the alternate
*> access path bound to storage outside the record area. (The screen implements the WITHIN-A-RECORD
*> half of SR2 for data-name-1; the category half and data-name-2 are recorded PARTIAL.)
IDENTIFICATION DIVISION.
PROGRAM-ID. P699RKX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699rkx.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS WS-OUTSIDE.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
WORKING-STORAGE SECTION.
01 WS-OUTSIDE PIC X(3).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb743-record-key-alphabetic
*> rules: [SR-12.4.5.12.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR2's category arm over the OTHER excluded neighbour of category
*> alphanumeric. PIC A is category ALPHABETIC (8.5.2.3), a category of its own; 8.8.4.2.4's "A class
*> alphabetic operand shall be treated as though it were an operand of class alphanumeric" is a
*> COMPARISON rule and not a category identity, so an alphabetic key is not "of category
*> alphanumeric" and SR2 refuses it. This case exists because the storage model folds PIC A into
*> PicCategory.Alphanumeric: without it, a screen written as a bare category comparison would pass
*> and nothing would say so (kb/Work PB743; the model carries PicInfo.IsAlphabetic for exactly this).
*> Refused at 85, 2014 and 2023; COBOL-2002 admits the key (§2002:8.5.2.1: an alphabetic item is treated as an alphanumeric
*> one where no rule expressly permits it; kb/Work PB5871, golden pb5871-keys-status-alphabetic-2002).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB743RKALPHA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb743rkalpha.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC A(5).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb743-record-key-numeric
*> rules: [SR-12.4.5.12.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR2, the CATEGORY arm - "Data-name-1 and data-name-2 shall reference a
*> data item of category alphanumeric or category national within a record description entry
*> associated with the file-name specified in this file control entry."
*> The sentence joins TWO obligations with the word "within": a CATEGORY and a LOCATION. Only the
*> location half was screened, so a PIC 9(5) prime key compiled clean, ran, and built an index on an
*> operand the standard forbids as a key (kb/Work PB743, measured: OPEN=00 / WRITE=00, zero
*> diagnostics). IX-KEY here satisfies the LOCATION half exactly - it is inside this file's record
*> description - which is what makes the case a discriminator for the category arm alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB743RKNUM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb743rknum.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC 9(5).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb850-record-key-alphanumeric-edited
*> rules: [SR-12.4.5.12.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR2: "Data-name-1 and data-name-2 shall reference a data item of
*> category alphanumeric or category national". PIC XXBXX is category ALPHANUMERIC-EDITED (8.5.2.4),
*> which 8.5.2.1 Table 2 lists as a category of its own, and 8.5.2.1 says "Use of the name of a data
*> class or data category in the rules of COBOL refers to the category unless class is specifically
*> indicated". The model carries the edited category as PicCategory.Alphanumeric with an edit mask, so
*> a screen that read the category alone accepted this key without a word (kb/Work PB850).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850RKAE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb850rkae.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC XXBXX.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb1073-prime-key-dynamic-length-item
*> rules: [SR-12.4.5.12.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.12.3 SR3 - "Data-name-1 and data-name-2 shall not reference a variable-length
*> data item." 8.5.1.11.1 defines the term: "a dynamic-capacity table or a dynamic-length elementary
*> item", and IX-KEY below is the second kind (DYNAMIC LENGTH, 8.5.1.10). The record key of an indexed
*> file is located by BYTE POSITION and compared byte for byte, and a dynamic-length item has neither a
*> fixed position nor a fixed length. The table arm is a key under OCCURS, which SR1 already reports
*> (kb/Work PB1073), so this program is the elementary arm. DYNAMIC LENGTH is a COBOL-2014
*> introduction, so the rule is exercised from 2014 up.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1073PRIMEDYN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb1073primedyn.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X DYNAMIC LENGTH.
   05 IX-DATA PIC X(2).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
