*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1139_merge_in_sort_procedure_allowed
*> rules: [SR-14.9.24.3-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1139 - THE EDITION SPLIT OF MERGE'S SORT/MERGE-PROCEDURE BAN: COBOL-2014 STILL ALLOWS IT (compile-only).
      *>   cite.py --check E.2 "A MERGE statement is now prohibited in an output procedure of another MERGE statement"
      *>     -> the §2023:14.9.24.3 SR1 text is new at 2023 (Annex E.2 item 20: "now prohibited"); the prior editions
      *>     allowed a MERGE there, so the same statement that negative/pb1139-merge-in-sort-procedure refuses at 2023
      *>     compiles at 2014. A FILE SORT in the same place is refused at EVERY edition (its rule, §2023:14.9.40.3 SR3,
      *>     "SORT already disallowed it"): negative/pb1139-sort-in-sort-procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139M14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1139m14.tmp".
           SELECT SW2 ASSIGN TO "pb1139m14s.tmp".
           SELECT F1 ASSIGN TO "pb1139m141.dat".
           SELECT F2 ASSIGN TO "pb1139m142.dat".
           SELECT F3 ASSIGN TO "pb1139m143.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           DISPLAY "OK"
           GOBACK.
       LOADIT SECTION.
       L1.
           MERGE SW2 ASCENDING KEY SK2 USING F1 F2 GIVING F3.
END PROGRAM PB1139M14.
*>--- test
*> id: pb6393-merge-in-refused-sort-input-procedure
*> rules: [SR-14.9.24.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6393. ISO 14.9.24.3 SR1: "A MERGE statement may appear anywhere in the procedure division except in ... an output
      *> procedure of another MERGE statement, or an input or output procedure of a file
      *> format SORT statement" (cite.py OK). The SORT below is refused (its KEY data-name NOTKEY is described in no record of SF,
      *> 14.9.40.3 SR6 a), COBOL1757), but its INPUT PROCEDURE IN-P is written and resolves, and the MERGE written in IN-P stands in an input
      *> procedure of a file SORT whatever else is wrong with the SORT. At COBOL-2023 the MERGE there is a removal (Annex E.2
      *> item 20): COBOL1572. Fails if the placement rule reads only the SORT statements the binder accepted, which is how this
      *> MERGE drew no report while the RELEASE rules already counted the refused SORT's procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6393M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6393sf.tmp".
           SELECT MF ASSIGN TO "pb6393mf.tmp".
           SELECT I1 ASSIGN TO "pb6393i1.txt" ORGANIZATION LINE SEQUENTIAL.
           SELECT I2 ASSIGN TO "pb6393i2.txt" ORGANIZATION LINE SEQUENTIAL.
           SELECT O1 ASSIGN TO "pb6393o1.txt" ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(10).
       SD MF.
       01 MR PIC X(10).
       FD I1.
       01 I1R PIC X(10).
       FD I2.
       01 I2R PIC X(10).
       FD O1.
       01 O1R PIC X(10).
       WORKING-STORAGE SECTION.
       01 NOTKEY PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY NOTKEY INPUT PROCEDURE IS IN-P GIVING O1.
           STOP RUN.
       IN-P.
           MERGE MF ON ASCENDING KEY MR USING I1 I2 GIVING O1.
*>--- test
*> id: pb1139-merge-same-area
*> rules: [SR-14.9.24.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1139 - TWO FILE-NAMES OF ONE MERGE IN THE SAME SAME AREA CLAUSE ARE REFUSED.
      *>   cite.py --check 14.9.24.3 "No pair of file-names in a MERGE statement may be specified in the same SAME
      *>     AREA, SAME SORT AREA, or SAME SORT-MERGE AREA clause." -> OK §2023:14.9.24.3 SR11
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139I.tmp".
           SELECT SW2 ASSIGN TO "PB1139Is2.tmp".
           SELECT F1 ASSIGN TO "PB1139I1.dat".
           SELECT F2 ASSIGN TO "PB1139I2.dat".
           SELECT F3 ASSIGN TO "PB1139I3.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3
           STOP RUN.
*>--- test
*> id: pb1139-merge-same-record-area
*> rules: [SR-14.9.24.3-11]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A USING FILE AND A GIVING FILE OF ONE MERGE IN ONE SAME RECORD AREA CLAUSE ARE REFUSED.
      *>   cite.py --check 14.9.24.3 "The only file-names in a MERGE statement that may be specified in the same SAME
      *>     RECORD AREA clause are those associated with the GIVING phrase." -> OK §2023:14.9.24.3 SR11
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139J.tmp".
           SELECT SW2 ASSIGN TO "PB1139Js2.tmp".
           SELECT F1 ASSIGN TO "PB1139J1.dat".
           SELECT F2 ASSIGN TO "PB1139J2.dat".
           SELECT F3 ASSIGN TO "PB1139J3.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F3.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3
           STOP RUN.
*>--- test
*> id: pb1139-sort-same-sort-area
*> rules: [SR-14.9.24.3-11, SR-14.9.40.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1139 - TWO FILE-NAMES OF ONE SORT IN THE SAME SAME SORT AREA CLAUSE ARE REFUSED.
      *>   cite.py --check 14.9.40.3 "No pair of file-names in the same SORT statement may be specified in the same
      *>     SAME SORT AREA or SAME SORT-MERGE AREA clause." -> OK §2023:14.9.40.3 SR10
      *> SW (file-name-1) and F1 (a USING file) are one pair of the statement's file-names. The SAME clauses were
      *> parsed and discarded, so nothing could read them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139G.tmp".
           SELECT SW2 ASSIGN TO "PB1139Gs2.tmp".
           SELECT F1 ASSIGN TO "PB1139G1.dat".
           SELECT F2 ASSIGN TO "PB1139G2.dat".
           SELECT F3 ASSIGN TO "PB1139G3.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR SW F1.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2
           STOP RUN.
*>--- test
*> id: pb995-merge-record-size-using-giving
*> rules: [SR-14.9.24.3-3, SR-14.9.24.3-12]
*> portable: unverified
*>---
      *> kb/Work PB995 - MERGE'S TWIN OF THE SORT RECORD-SIZE RULES (the USING half had no owner before this note).
      *>   cite.py --check 14.9.24.3 "If the file description entry for file-name-1 describes variable-length records,
      *>     the file description entry for file-name-2 or file-name-3 shall describe neither records smaller than the
      *>     smallest record nor larger than the largest record described for file-name-1. If the file description entry
      *>     for file-name-1 describes fixed-length records, the file description entry for file-name-2 or file-name-3
      *>     shall not describe a record that is larger than the record described for file-name-1." -> OK §2023:14.9.24.3 SR3
      *>   cite.py --check 14.9.24.3 "If the GIVING phrase is specified and the file description entry for file-name-4
      *>     describes variable-length records, the file description entry for file-name-1 shall describe neither
      *>     records smaller than the smallest record nor larger than the largest record described for file-name-4. If
      *>     the file description entry for file-name-4 describes fixed-length records, the file description entry for
      *>     file-name-1 shall not describe a record that is larger than the record described for file-name-4."
      *>     -> OK §2023:14.9.24.3 SR12
      *> Each statement below breaks one arm and is refused (COBOL1757); the legal twin is in
      *> 85/pb995_sort_merge_record_size_ranges:
      *>   1  SD fixed 5, one USING file of 5 and the other of 9          MERGE SR3, "file-name-2 or file-name-3": the
      *>      SECOND USING file is checked as well as the first
      *>   2  SD VARYING 3 TO 5, USING files of 5 and 2 (2 < 3)           SR3, variable arm, smaller than the smallest
      *>   3  SD fixed 5, GIVING a fixed 3-byte file                      SR12, fixed arm
      *>   4  SD VARYING 3 TO 5, GIVING a variable file of 4 TO 8        SR12, variable arm, the SD's smallest is smaller
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB995NG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SDF ASSIGN TO "pb995mf.tmp".
           SELECT SDV ASSIGN TO "pb995mv.tmp".
           SELECT IN5 ASSIGN TO "pb995m5.dat".
           SELECT IN5B ASSIGN TO "pb995m5b.dat".
           SELECT IN9 ASSIGN TO "pb995m9.dat".
           SELECT IN2 ASSIGN TO "pb995m2.dat".
           SELECT OUF3 ASSIGN TO "pb995mof3.dat".
           SELECT OUV48 ASSIGN TO "pb995mov48.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SDF.
       01 SF-REC.
          05 SF-K PIC XX.
          05 SF-X PIC XXX.
       SD SDV
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
       01 SV-REC.
          05 SV-K PIC XX.
          05 SV-X PIC XXX.
       FD IN5.
       01 I5-REC PIC X(5).
       FD IN5B.
       01 I5B-REC PIC X(5).
       FD IN9.
       01 I9-REC PIC X(9).
       FD IN2.
       01 I2-REC PIC X(2).
       FD OUF3.
       01 OF3-REC PIC X(3).
       FD OUV48
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 OV48-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SDF ASCENDING KEY SF-K USING IN5 IN9 GIVING OUF3
           MERGE SDV ASCENDING KEY SV-K USING IN5 IN2 GIVING OUV48
           MERGE SDF ASCENDING KEY SF-K USING IN5 IN5B GIVING OUF3
           MERGE SDV ASCENDING KEY SV-K USING IN5 IN5B GIVING OUV48
           STOP RUN.
*>--- test
*> id: message-tag-refused-merge-key
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-3 - A MERGE KEY OF CLASS MESSAGE-TAG IS REFUSED BY §2023:14.9.24.3 SR4c.
      *>   cite.py --check 14.9.24.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.24.3 SR4c
      *> The MERGE twin of message-tag-refused-sort-file-key: SMT is a level-1 USAGE MESSAGE-TAG record of the SD, 8
      *> bytes wide as a slot (DataItem.PointerByteWidth), so the USING and GIVING records are X(8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTMERGEK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mtmergek.tmp".
           SELECT MI1 ASSIGN TO "mtmergek1.dat".
           SELECT MI2 ASSIGN TO "mtmergek2.dat".
           SELECT MO1 ASSIGN TO "mtmergeko.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SMT USAGE MESSAGE-TAG.
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       FD MO1.
       01 MOR PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SMT USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-boolean
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2512 (review R1-3) - A MERGE KEY OF CLASS BOOLEAN IS REFUSED BY SR4 c).
      *>   cite.py --check 14.9.24.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.24.3 SR4c
      *> The MERGE twin of pb1173-sort-file-key-boolean: KB is PIC 1 USAGE BIT, class boolean (USAGE BIT is a
      *> COBOL-2002 construct, so the rule can only fire from 2002). Before this golden no MERGE case witnessed the
      *> boolean arm of the class screen.
      *> The USING and GIVING records are sized to the SD record (K1 + KB is two bytes), so the record-size rules
      *> (MERGE SR3, SR12) hold and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mb.tmp".
           SELECT MI1 ASSIGN TO "pb2512mb1.dat".
           SELECT MI2 ASSIGN TO "pb2512mb2.dat".
           SELECT MO1 ASSIGN TO "pb2512mbo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KB PIC 1 USAGE BIT.
       FD MI1.
       01 M1R PIC X(2).
       FD MI2.
       01 M2R PIC X(2).
       FD MO1.
       01 MOR PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY KB USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-dynamic-length
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2512 - A MERGE KEY THAT IS A DYNAMIC-LENGTH ITEM IS REFUSED BY SR4 d).
      *>   cite.py --check 14.9.24.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item, or an item subordinate to a dynamic-capacity table."
      *>     -> OK 14.9.24.3 4) d)   (MERGE prints a comma before "or an item subordinate"; SORT 14.9.40.3 6) d) does not)
      *> SK is PIC X DYNAMIC LENGTH (a COBOL-2014 construct), so the rule can only fire from 2014.
      *> The USING and GIVING records are sized to the SD record (K1 + SK is 1 to 4 bytes), so the record-size rules (MERGE SR3, SR12) hold
      *> and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512md.tmp".
           SELECT MI1 ASSIGN TO "pb2512md1.dat".
           SELECT MI2 ASSIGN TO "pb2512md2.dat".
           SELECT MO1 ASSIGN TO "pb2512mdo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 SK PIC X DYNAMIC LENGTH LIMIT 3.
       FD MI1.
       01 M1R PIC X(4).
       FD MI2.
       01 M2R PIC X(4).
       FD MO1.
       01 MOR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SK USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-not-in-record
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2512 (review R1-1) - A MERGE KEY MUST BE DESCRIBED IN A RECORD OF THE MERGE FILE, AND THE REFUSAL
      *> CITES MERGE'S RULE, NOT SORT'S.
      *>   cite.py --check 14.9.24.3 "The data items identified by key data-names shall be described in records
      *>     associated with file-name-1." -> OK §2023:14.9.24.3 SR4a
      *> WK is a WORKING-STORAGE item, not part of any record of SW, so it cannot be a key. The MERGE twin of
      *> pb1173-sort-file-key-not-in-record: the refusal used to read "(ISO §2023:14.9.40.3 SR6a)", SORT's clause, for a
      *> MERGE statement; the golden's expect pins "§2023:14.9.24.3 SR4a".
      *> The USING and GIVING records are sized to the SD record (one byte), so the record-size rules (MERGE SR3,
      *> SR12) hold and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mn.tmp".
           SELECT MI1 ASSIGN TO "pb2512mn1.dat".
           SELECT MI2 ASSIGN TO "pb2512mn2.dat".
           SELECT MO1 ASSIGN TO "pb2512mno.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
       FD MI1.
       01 M1R PIC X(1).
       FD MI2.
       01 M2R PIC X(1).
       FD MO1.
       01 MOR PIC X(1).
       WORKING-STORAGE SECTION.
       01 WK PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY WK USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-occurs
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A MERGE KEY UNDER OCCURS IS REFUSED BY §2023:14.9.24.3 SR4b AND f).
      *>   cite.py --check 14.9.24.3 "Key data names shall not be subject to any OCCURS clauses." ->
      *>     OK §2023:14.9.24.3 SR4b
      *> The MERGE twin of negative/pb1173-sort-file-key-occurs, through the same key-admissibility predicate.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173MC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173mc.tmp".
           SELECT MI1 ASSIGN TO "pb1173mc1.dat".
           SELECT MI2 ASSIGN TO "pb1173mc2.dat".
           SELECT MO1 ASSIGN TO "pb1173mco.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KOCC PIC X OCCURS 2.
       FD MI1.
       01 M1R PIC X(3).
       FD MI2.
       01 M2R PIC X(3).
       FD MO1.
       01 MOR PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY KOCC USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-odo-group
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2512 - A MERGE KEY THAT IS A GROUP HOLDING AN OCCURS DEPENDING TABLE IS REFUSED BY SR4 d), IN
      *> MERGE'S OWN WORDS.
      *>   cite.py --check 14.9.24.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item, or an item subordinate to a dynamic-capacity table."
      *>     -> OK 14.9.24.3 4) d)   (MERGE prints a comma before "or an item subordinate"; SORT 14.9.40.3 6) d) does not)
      *>   cite.py --check 13.18.38.4 "is an occurs-depending group item" -> OK 13.18.38.4 8)
      *> KODO has an entry subordinate to it that specifies DEPENDING, so it is an occurs-depending group item. The
      *> refusal quotes the clause verbatim, comma included: the SORT twin (pb1173-sort-file-key-odo-group) quotes
      *> SORT 14.9.40.3 6) d), whose copy has no comma, and a quote that mixed them up would pass cite.py, which
      *> ignores punctuation (the golden's expect pins the comma).
      *> The USING and GIVING records are sized to the SD record (CNT + KODO is 2 to 4 bytes), so the record-size rules (MERGE SR3, SR12) hold
      *> and the key rule is the ONE reason the program is refused.
      *> EVERY EDITION'S OWN TEXT FORBIDS THE KEY (docs/conformance/3/D-SKE.md, kb/Work PB5321), so it is refused at 85, 2002,
      *> 2014 and 2023: §1985:XI.4.1.3 SR4c "The data items identified by key data-names must not be group items that
      *> contain variable occurrence data items" (the --std 85 refusal quotes it) and §2002:14.8.23.2 SR4d "The data items
      *> identified by key data-name shall not be variable-length data items".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mo.tmp".
           SELECT MI1 ASSIGN TO "pb2512mo1.dat".
           SELECT MI2 ASSIGN TO "pb2512mo2.dat".
           SELECT MO1 ASSIGN TO "pb2512moo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 CNT PIC 9.
          05 KODO.
             10 KODE PIC X OCCURS 1 TO 3 DEPENDING ON CNT.
       FD MI1.
       01 M1R PIC X(4).
       FD MI2.
       01 M2R PIC X(4).
       FD MO1.
       01 MOR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY KODO USING MI1 MI2 GIVING MO1
           STOP RUN.
