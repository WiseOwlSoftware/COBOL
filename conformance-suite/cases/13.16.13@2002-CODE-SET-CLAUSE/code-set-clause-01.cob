      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-code-set-forms
      *> rules: [2002-FMT-13.16.13.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.13.1 - every arm of the CODE-SET general format in
      *> a file description entry of a sequential file:
      *>   FA  CODE-SET IS alphabet-name-1
      *>   FB  CODE-SET FOR ALPHANUMERIC IS alphabet-name-1
      *>   FC  CODE-SET FOR NATIONAL IS alphabet-name-2
      *>   FD1 CODE-SET IS alphabet-name-1 alphabet-name-2
      *>   FE  CODE-SET FOR NATIONAL IS alphabet-name-2
      *>                FOR ALPHANUMERIC IS alphabet-name-1
      *>   FF  CODE-SET FOR ALPHANUMERIC IS alphabet-name-1
      *>                FOR NATIONAL IS alphabet-name-2
      *>       (the FOR group carries choice indicators: one or both, in
      *>       any order - the 2002 page 293 diagram)
      *> FD1, FE and FF name both alphabets, so they have no record
      *> description entry: §2002:13.16.13.2 SR3 "either alphabet-name-1
      *> or alphabet-name-2 may be specified, but not both" holds only
      *> "If there are record description entries associated with the
      *> file" (cite.py OK), and §2002:13.16.13.3 GR4 "If there are no
      *> record description entries associated with the file, the
      *> record description used for conversion is the description of
      *> the identifier or literal specified in the FROM phrase"
      *> (cite.py OK) contemplates such a file; it is read INTO.
      *> GR4's record-less sentence speaks only of WRITE/REWRITE FROM;
      *> the READ INTO legs rest on §2002:14.8.29.3 GR5: a READ INTO
      *> with no record description entries "proceeds as though there
      *> were one record description entry describing an alphanumeric
      *> group item of the maximum size established by the RECORD
      *> clause" (cite.py OK), and §2002:13.16.13.3 GR3 "the specified
      *> alphabet is used for code-set conversion of all data items in
      *> each record" (cite.py OK) converts that alphanumeric record
      *> with alphabet-name-1.
      *> A-EBC is EBCDIC, an implementor code-name-1 (§2002:12.2.6.2
      *> SR15, cite.py OK); N-U is UTF-16.
      *>
      *> DERIVATION. §2002:13.16.13.3 GR1 converts "from the native
      *> character set to the coded character set on the storage medium
      *> during output operations" and back on input (cite.py OK), and
      *> GR2 makes the medium's alphanumeric code set "the one
      *> referenced by alphabet-name-1" (cite.py OK). So:
      *>   FA writes ABCD, reads it back           -> FA=ABCD
      *>   FB writes EFGH, reads it back           -> FB=EFGH
      *>   FC writes N"WXYZ", reads it back        -> FC OK
      *>   RA (no CODE-SET) reads FA's medium bytes: EBCDIC A..D are
      *>   X"C1C2C3C4"                             -> RA EBCDIC
      *>   RB reads FB's medium: E..H X"C5C6C7C8"  -> RB EBCDIC
      *>   FD1 reads FA's medium, converting back  -> FD1=ABCD
      *>   FE reads FB's medium, converting back   -> FE=EFGH
      *>   FF reads FA's medium, converting back   -> FF=ABCD
      *> A form the compiler refused fails the compile; an arm that
      *> dropped its alphabet leaves native bytes on the medium (RA/RB
      *> NATIVE) or does not convert back (FD1/FE/FF wrong).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CDS01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET N-U FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g2cds01a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "g2cds01b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FC ASSIGN TO "g2cds01c.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FD1 ASSIGN TO "g2cds01a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FE ASSIGN TO "g2cds01b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FF ASSIGN TO "g2cds01a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RA ASSIGN TO "g2cds01a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RB ASSIGN TO "g2cds01b.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA CODE-SET IS A-EBC.
       01  FA-REC PIC X(4).
       FD  FB CODE-SET FOR ALPHANUMERIC IS A-EBC.
       01  FB-REC PIC X(4).
       FD  FC CODE-SET FOR NATIONAL IS N-U.
       01  FC-REC PIC N(4).
       FD  FD1 CODE-SET IS A-EBC N-U
               RECORD CONTAINS 4 CHARACTERS.
       FD  FE CODE-SET FOR NATIONAL IS N-U FOR ALPHANUMERIC IS A-EBC
               RECORD CONTAINS 4 CHARACTERS.
       FD  FF CODE-SET FOR ALPHANUMERIC IS A-EBC FOR NATIONAL IS N-U
               RECORD CONTAINS 4 CHARACTERS.
       FD  RA.
       01  RA-REC PIC X(4).
       FD  RB.
       01  RB-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA FB FC
           MOVE "ABCD" TO FA-REC
           MOVE "EFGH" TO FB-REC
           MOVE N"WXYZ" TO FC-REC
           WRITE FA-REC
           WRITE FB-REC
           WRITE FC-REC
           CLOSE FA FB FC
           OPEN INPUT FA FB FC
           READ FA
           READ FB
           READ FC
           DISPLAY "FA=" FA-REC
           DISPLAY "FB=" FB-REC
           IF FC-REC = N"WXYZ"
               DISPLAY "FC OK"
           ELSE
               DISPLAY "FC BAD"
           END-IF
           CLOSE FA FB FC
           OPEN INPUT RA RB
           READ RA
           READ RB
           IF RA-REC = X"C1C2C3C4"
               DISPLAY "RA EBCDIC"
           ELSE
               DISPLAY "RA NATIVE"
           END-IF
           IF RB-REC = X"C5C6C7C8"
               DISPLAY "RB EBCDIC"
           ELSE
               DISPLAY "RB NATIVE"
           END-IF
           CLOSE RA RB
           OPEN INPUT FD1
           READ FD1 INTO WS-X
           CLOSE FD1
           DISPLAY "FD1=" WS-X
           MOVE SPACES TO WS-X
           OPEN INPUT FE
           READ FE INTO WS-X
           CLOSE FE
           DISPLAY "FE=" WS-X
           MOVE SPACES TO WS-X
           OPEN INPUT FF
           READ FF INTO WS-X
           CLOSE FF
           DISPLAY "FF=" WS-X
           GOBACK.
       END PROGRAM G2CDS01.
      *>--- test
      *> id: g2cs401_selected_entry_conversion
      *> rules: [2002-GR-13.16.13.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.13.3 GR4 - "If record description entries associated
      *> with the file contain a SELECT WHEN clause, a record description
      *> entry is selected by evaluation of those SELECT WHEN clauses. If
      *> there are no record description entries associated with the
      *> file, the record description used for conversion is the
      *> description of the identifier or literal specified in the FROM
      *> phrase of a WRITE or REWRITE statement specifying the FILE
      *> option. Alphabet-name-1 is used for code-set conversion of each
      *> data item described with usage display in the selected record
      *> description entry." NOTE: "There is no conversion of data items
      *> described with other usages unless a FORMAT clause applies."
      *>   cite.py --check "§2002:13.16.13.3 GR4" -> OK
      *> A-EBC is code-name-1 EBCDIC; §2002:12.2.6.3 GR7i leaves its
      *> set and correspondence to the implementor (cite.py OK), defined
      *> as IBM CCSID 37 (docs/conformance DOC-A.1-183/184): A=X'C1',
      *> B=X'C2', P=X'D7', X=X'E7', 1=X'F1'. ORD of a native character is
      *> its code unit plus 1. FR/FV read the same files with no CODE-SET.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   SELECT WHEN leg (FC): REC-A is selected (A-KEY = "A"); A-KEY
      *>   and A-TEXT are usage display and converted, A-NUM is binary
      *>   and crosses as its own bytes:
      *>     A KEY 194 / A NUM RAW SAME / A TEXT 232
      *>   REC-B is selected by OTHER (B-KEY = "B"); all display:
      *>     B KEY 195 / B TEXT 216
      *>   record-less leg (FW): WRITE FILE FW FROM W converts by W's
      *>   description, two alphanumeric and one numeric display item
      *>   "A" "B" 1:                          => W 194 195 242
      *> A leg fails if the binary item is converted (RAW DIFF), if a
      *> display item is not converted (66, 89, 67, 81, 50), or if the
      *> record-less WRITE FILE is refused or written unconverted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS401.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "G2CS401C.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FR ASSIGN TO "G2CS401C.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FW ASSIGN TO "G2CS401W.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FV ASSIGN TO "G2CS401W.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FC CODE-SET IS A-EBC.
       01  REC-A SELECT WHEN IS-A.
           05 A-KEY    PIC X.
              88 IS-A  VALUE "A".
           05 A-NUM    PIC 9(4) COMP.
           05 A-TEXT   PIC X(3).
       01  REC-B SELECT WHEN OTHER.
           05 B-KEY    PIC X.
           05 B-TEXT   PIC X(5).
       FD  FR.
       01  RR          PIC X(6).
       FD  FW CODE-SET IS A-EBC RECORD CONTAINS 3 CHARACTERS.
       FD  FV RECORD CONTAINS 3 CHARACTERS.
       01  RV          PIC X(3).
       WORKING-STORAGE SECTION.
       01  W.
           05 W1       PIC X(2) VALUE "AB".
           05 W2       PIC 9 VALUE 1.
       01  WN          PIC 9(4) COMP.
       01  WN-X REDEFINES WN PIC X(2).
       01  O           PIC 999.
       01  O2          PIC 999.
       01  O3          PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FC.
           MOVE "A" TO A-KEY.
           MOVE 16706 TO A-NUM.
           MOVE "XYZ" TO A-TEXT.
           WRITE REC-A.
           MOVE "B" TO B-KEY.
           MOVE "PQRST" TO B-TEXT.
           WRITE REC-B.
           CLOSE FC.
           MOVE 16706 TO WN.
           OPEN INPUT FR.
           READ FR AT END CONTINUE END-READ.
           MOVE FUNCTION ORD(RR(1:1)) TO O.
           DISPLAY "A KEY " O.
           IF RR(2:2) = WN-X
               DISPLAY "A NUM RAW SAME"
           ELSE
               DISPLAY "A NUM RAW DIFF"
           END-IF.
           MOVE FUNCTION ORD(RR(4:1)) TO O.
           DISPLAY "A TEXT " O.
           READ FR AT END CONTINUE END-READ.
           MOVE FUNCTION ORD(RR(1:1)) TO O.
           DISPLAY "B KEY " O.
           MOVE FUNCTION ORD(RR(2:1)) TO O.
           DISPLAY "B TEXT " O.
           CLOSE FR.
           OPEN OUTPUT FW.
           WRITE FILE FW FROM W.
           CLOSE FW.
           OPEN INPUT FV.
           READ FV AT END CONTINUE END-READ.
           MOVE FUNCTION ORD(RV(1:1)) TO O.
           MOVE FUNCTION ORD(RV(2:1)) TO O2.
           MOVE FUNCTION ORD(RV(3:1)) TO O3.
           DISPLAY "W " O " " O2 " " O3.
           CLOSE FV.
           GOBACK.
       END PROGRAM G2CS401.
