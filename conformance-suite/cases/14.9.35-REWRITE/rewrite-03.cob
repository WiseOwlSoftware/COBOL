      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c25-rewrite-lock-phrase-automatic
      *> rules: [SR-14.9.35.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.35.3 SR4 — WITH NO LOCK on a REWRITE of a file whose
      *> LOCK MODE clause specifies AUTOMATIC.
      *> "If automatic locking has been specified for the rewrite file,
      *> neither the WITH LOCK phrase nor the WITH NO LOCK phrase shall
      *> be specified."
      *> cite.py: OK  §2023:14.9.35.3 SR4  (Syntax rules)
      *> cite.py: OK  §2023:12.4.5.9.4 GR4  (General rules) - "If the
      *> AUTOMATIC phrase is specified, the lock mode is automatic."
      *> The LOCK MODE clause and the lock phrase are COBOL 2002
      *> facilities, so the rejection applies from 2002 on. The file is
      *> INDEXED with sequential access and a SHARING clause; the only
      *> defect is the lock phrase against automatic locking (the WITH
      *> LOCK spelling of the same violation is covered by the same
      *> check and is not repeated). No APPLY COMMIT clause (SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X-FILE ASSIGN TO "L1C25N4.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD X-FILE.
       01 X-REC.
          05 X-KEY  PIC X(4).
          05 X-DATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O X-FILE.
           READ X-FILE.
           REWRITE X-REC WITH NO LOCK.
           CLOSE X-FILE.
           STOP RUN.
      *>--- test
      *> id: l1c25-rewrite-from-invalid-move-sender
      *> rules: [SR-14.9.35.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.35.3 SR6 — REWRITE record-name-1 FROM identifier-1
      *> whose MOVE to record-name-1 is invalid.
      *> "If record-name-1 is specified, identifier-1 or literal-1 shall
      *> be valid as a sending operand in a MOVE statement specifying
      *> record-name-1 as the receiving operand."
      *> cite.py: OK  §2023:14.9.35.3 SR6  (Syntax rules)
      *> cite.py: OK  §2023:14.9.25.3 SR10  (Syntax rules) - "table 16,
      *> Validity of types of MOVE statements, specifies the validity
      *> of the move."
      *> Table 16: sending Alphabetic -> receiving Numeric = "No".
      *> R-REC is an elementary numeric record PIC 9(5); WS-ALPHA is
      *> alphabetic PIC A(5). MOVE WS-ALPHA TO R-REC is invalid, so the
      *> REWRITE ... FROM WS-ALPHA violates SR6 and nothing else: the
      *> file is RELATIVE with sequential access (no INVALID KEY, SR2),
      *> record-name-1 is a record of this FD (SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FILE ASSIGN TO "L1C25N6.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD R-FILE.
       01 R-REC PIC 9(5).
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC A(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O R-FILE.
           READ R-FILE.
           REWRITE R-REC FROM WS-ALPHA.
           CLOSE R-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-bit-misaligned
      *> rules: [SR-14.9.35.3-7, 2002-SR-14.8.33.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR7b "it is aligned on a byte boundary": B2 starts at bit 3 of BT. Expected: COBOL7353.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N10.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 BT.
          05 B1 PIC 1(3) BIT.
          05 B2 PIC 1(8) BIT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM B2.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5640-rewrite-file-bit-refmod-data-length
      *> rules: [SR-14.9.35.3-7, 2002-SR-14.8.33.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5640 review R1-1. §2023:14.9.35.3 SR7a (and the 2002/2014 forms): a bit identifier-1 with the FILE phrase has subscripting and reference modification of only fixed-point numeric literals, the length included, at every edition, so B8(1:L) with the data-name L is refused. Expected: COBOL7353.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5640R01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5640R01.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(1).
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM B8(1:L).
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-rewrite-file-numeric-function
      *> rules: [SR-14.9.35.3-8, 2002-SR-14.8.33.2-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.33.2 SR8 "If identifier-1 references an intrinsic function and the FILE phrase is
      *> specified, identifier-1 shall reference an alphanumeric or national function." Expected: COBOL1914.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N08.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM FUNCTION LENGTH(W10).
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb3229-rewrite-from-strong-group-function
      *> rules: [SR-14.9.35.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB3229 review round 1, R1-1, the REWRITE sibling of
      *> pb3229-write-from-strong-group-function. §2023:14.9.35.3 SR9: "If identifier-1 references a
      *> function and the FILE phrase is not specified, identifier-1 shall reference an alphanumeric,
      *> boolean, or national function." P3229RF returns G, of the strong type T, whose class and
      *> category are the type-name T (§2023:8.5.2.1; §2023:8.4.3.2.4 GR1 gives the function's
      *> temporary item its RETURNING item's category), so the REWRITE is refused, naming the category
      *> T. At COBOL-2002 the rule restricts only an intrinsic function (§2002:14.8.33.2 SR9), so the
      *> refusal starts at COBOL-2014 ("a function").
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P3229RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 T1 PIC X(5).
          05 T2 PIC 9(5).
       LINKAGE SECTION.
       01 G TYPE T.
       PROCEDURE DIVISION RETURNING G.
           MOVE "ABCDE" TO T1 OF G
           MOVE 12345 TO T2 OF G
           GOBACK.
       END FUNCTION P3229RF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3229RW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P3229RF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p3229rw.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F
           READ F
           REWRITE R FROM FUNCTION P3229RF
           CLOSE F
           STOP RUN.
       END PROGRAM P3229RW.
      *>--- test
      *> id: pb5645_rewrite_from_intrinsic_numeric_refused
      *> rules: [SR-14.9.35.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5645. §2002:14.8.33.2 SR9 - "If identifier-1
      *>   references an intrinsic function and the FILE phrase is
      *>   not specified, identifier-1 shall reference an
      *>   alphanumeric, boolean, or national function." (cite.py:
      *>   OK). FUNCTION LENGTH returns an integer, a numeric
      *>   function, so REWRITE FROM it is refused, COBOL1914, at
      *>   COBOL-2002 and at every later edition
      *>   (§2023:14.9.35.3 SR9). The user-defined-function half of
      *>   the rule is the twin g2rw09_from_user_defined_numeric_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5645B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5645b.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F
           READ F
           REWRITE R FROM FUNCTION LENGTH(W)
           CLOSE F
           STOP RUN.
       END PROGRAM PB5645B.
      *>--- test
      *> id: pb5645_rewrite_from_user_function_refused
      *> rules: [SR-14.9.35.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5645. §2023:14.9.35.3 SR9 - "If identifier-1
      *>   references a function and the FILE phrase is not
      *>   specified, identifier-1 shall reference an alphanumeric,
      *>   boolean, or national function." (cite.py: OK). From
      *>   COBOL-2014 on the rule is on ANY function
      *>   (§2014:14.9.33.2 SR8), so a user-defined function whose
      *>   result is numeric is refused, COBOL1914. At COBOL-2002 the
      *>   same program is accepted (SR9 there names only an
      *>   intrinsic function, §2002:14.8.33.2 SR9; the accepted
      *>   twin is g2rw09_from_user_defined_numeric_function).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB5645N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       MAIN-F.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION PB5645N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5645A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB5645N.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5645a.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F
           READ F
           REWRITE R FROM FUNCTION PB5645N
           CLOSE F
           STOP RUN.
       END PROGRAM PB5645A.
