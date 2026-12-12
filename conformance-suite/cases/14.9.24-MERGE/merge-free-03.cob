*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1173-merge-key-pointer
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A MERGE KEY OF CLASS POINTER IS REFUSED BY §2023:14.9.24.3 SR4c.
      *>   cite.py --check 14.9.24.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.24.3 SR4c
      *> The MERGE twin of negative/pb1173-sort-file-key-pointer: SPR is a level-1 USAGE POINTER record of the SD, and
      *> the key rule is asked before the record's image is.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> The SD record is one USAGE POINTER, which this implementation gives 8 bytes (DataItem.PointerByteWidth; the size
      *> is the implementor's, 13.18.60.4 GR23), so the USING and GIVING records are X(8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173MP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173mp.tmp".
           SELECT MI1 ASSIGN TO "pb1173mp1.dat".
           SELECT MI2 ASSIGN TO "pb1173mp2.dat".
           SELECT MO1 ASSIGN TO "pb1173mpo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       FD MO1.
       01 MOR PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SPR USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1173-merge-key-variable-group
*> rules: [SR-14.9.24.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2512 - A MERGE KEY THAT IS A VARIABLE-LENGTH GROUP IS REFUSED BY SR4 d).
      *>   cite.py --check 14.9.24.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item, or an item subordinate to a dynamic-capacity table."
      *>     -> OK 14.9.24.3 4) d)   (MERGE prints a comma before "or an item subordinate"; SORT 14.9.40.3 6) d) does not)
      *>   cite.py --check 8.5.1.12.1 "A variable-length group is a group item whose data description has at least one
      *>     dynamic-length elementary item or dynamic-capacity table as a subordinate item." -> OK 8.5.1.12.1
      *> KVG holds a dynamic-length elementary item, so it is a variable-length group (a COBOL-2014 construct).
      *> The USING and GIVING records are sized to the SD record (K1 + KVG is 1 to 4 bytes), so the record-size rules (MERGE SR3, SR12) hold
      *> and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mv.tmp".
           SELECT MI1 ASSIGN TO "pb2512mv1.dat".
           SELECT MI2 ASSIGN TO "pb2512mv2.dat".
           SELECT MO1 ASSIGN TO "pb2512mvo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KVG.
             10 KD PIC X DYNAMIC LENGTH LIMIT 3.
       FD MI1.
       01 M1R PIC X(4).
       FD MI2.
       01 M2R PIC X(4).
       FD MO1.
       01 MOR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY KVG USING MI1 MI2 GIVING MO1
           STOP RUN.
*>--- test
*> id: pb1025-sort-key-after-dynamic-beyond-minimum
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1025 - ISO 14.9.40.3 SR6 g): in a file of
      *> variable-length records every key data item "shall be contained
      *> within the first x bytes of the record", x the minimum record
      *> size. SK follows NM, a dynamic-length item of LIMIT 10, so in a
      *> record where NM is full SK reaches byte 12 - past the minimum of
      *> 2 (13.18.43.4 GR9: NM at zero length). With trailing fixed
      *> material the same key is legal (2014/pb1025_key_after_dynamic_
      *> member); without it the rule rejects the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb1025neg2.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR.
          05 SN PIC X DYNAMIC LENGTH LIMIT 10.
          05 SK PIC 9(2).
       PROCEDURE DIVISION.
       P0.
           SORT SF ASCENDING SK
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT.
           STOP RUN.
       P-IN.
           MOVE "A" TO SN. MOVE 10 TO SK. RELEASE SR.
       P-OUT.
           DISPLAY "UNREACHED".
*>--- test
*> id: pb1173-sort-file-key-boolean
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY OF CLASS BOOLEAN IS REFUSED BY THE KEY-CLASS RULE.
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.40.3 SR6c
      *> KB is PIC 1 USAGE BIT, class boolean (USAGE BIT is a COBOL-2002 construct, so the rule can only fire from
      *> 2002). The statement used to compile clean.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fb.tmp".
           SELECT IN1 ASSIGN TO "pb1173fbi.dat".
           SELECT OU1 ASSIGN TO "pb1173fbo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KB PIC 1 USAGE BIT.
       FD IN1.
       01 IR PIC X(2).
       FD OU1.
       01 OR1 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KB USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-dynamic-length
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 + PB1052 — A FILE SORT KEY THAT IS A DYNAMIC-LENGTH ITEM IS REFUSED BY SR6 d), NOT BY A CAPABILITY.
      *>   cite.py --check 14.9.40.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item or an item subordinate to a dynamic-capacity table."
      *>     -> OK §2023:14.9.40.3 SR6d
      *> SK is PIC X DYNAMIC LENGTH (a COBOL-2014 construct). The statement was refused all along, but as "key 'SK' has
      *> no character image" — a statement about the compiler — where the standard names the case.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fd.tmp".
           SELECT IN1 ASSIGN TO "pb1173fdi.dat".
           SELECT OU1 ASSIGN TO "pb1173fdo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 SK PIC X DYNAMIC LENGTH LIMIT 3.
       FD IN1.
       01 IR PIC X(4).
       FD OU1.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SK USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-not-in-record
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY MUST BE DESCRIBED IN A RECORD OF THE SORT FILE.
      *>   cite.py --check 14.9.40.3 "The data items identified by key data-names shall be described in records
      *>     associated with file-name-1." -> OK §2023:14.9.40.3 SR6a
      *> WK is a WORKING-STORAGE item, not part of any record of SW, so it cannot be a key.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173nr.tmp".
           SELECT IN1 ASSIGN TO "pb1173nri.dat".
           SELECT OU1 ASSIGN TO "pb1173nro.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
       FD IN1.
       01 IR PIC X(1).
       FD OU1.
       01 OR1 PIC X(1).
       WORKING-STORAGE SECTION.
       01 WK PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY WK USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-odo-group
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY THAT IS A GROUP HOLDING AN OCCURS DEPENDING TABLE IS REFUSED.
      *>   cite.py --check 14.9.40.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item or an item subordinate to a dynamic-capacity table."
      *>     -> OK §2023:14.9.40.3 SR6d
      *>   cite.py --check 13.18.38.4 "is an occurs-depending group item" -> OK §2023:13.18.38.4 GR8
      *> KODO has an entry subordinate to it that specifies DEPENDING, so it is an occurs-depending group item and its
      *> length varies with CNT; SR6 e) takes "the same byte positions" as the key in every record, which no varying
      *> window can be. The statement used to compile clean.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> EVERY EDITION'S OWN TEXT FORBIDS THE KEY (docs/conformance/3/D-SKE.md, kb/Work PB5321), so it is refused at 85, 2002,
      *> 2014 and 2023: §1985:XI.4.4.3 SR4c "The data items identified by key data-names must not be group items that
      *> contain variable occurrence data items" (the --std 85 refusal quotes it) and §2002:14.8.36.2 SR6d "shall not be
      *> variable-length data items".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fo.tmp".
           SELECT IN1 ASSIGN TO "pb1173foi.dat".
           SELECT OU1 ASSIGN TO "pb1173foo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 CNT PIC 9.
          05 KODO.
             10 KODE PIC X OCCURS 1 TO 3 DEPENDING ON CNT.
       FD IN1.
       01 IR PIC X(4).
       FD OU1.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KODO USING IN1 GIVING OU1
           STOP RUN.
