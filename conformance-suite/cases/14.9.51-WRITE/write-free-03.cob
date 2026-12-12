*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_write_from_national_fn
*> rules: [SR-14.9.51.3-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.51.3 SR11 — WRITE record-name-1 FROM a NATIONAL function, no FILE phrase: admitted, and its value is written
      *> THE RULE: "If identifier-1 references a function and the FILE
      *>   phrase is not specified, identifier-1 shall reference an
      *>   alphanumeric, boolean, or national function."
      *>   cite.py --check 14.9.51.3 "If identifier-1 references a
      *>     function and the FILE phrase is not specified, identifier-1
      *>     shall reference an alphanumeric, boolean, or national
      *>     function" -> OK §2023:14.9.51.3 SR11
      *> SR4 of the same clause holds unconditionally:
      *>   cite.py --check 14.9.51.3 "If identifier-1 is a function-
      *>     identifier, it shall reference an alphanumeric or national
      *>     function" -> OK §2023:14.9.51.3 SR4
      *> A national function satisfies BOTH, so this arm is legal source
      *> under every reading. The refusal arm (an integer function) is
      *> conformance:cases/14.9.32-RELEASE/pb348-write-from-integer-function and the
      *> alphanumeric arm is conformance:2023/pb10_function_identifier_
      *> sending; this golden is the NATIONAL arm neither of them pins.
      *> (The boolean arm is deliberately not pinned here: SR11 admits
      *> it and SR4 does not — see the row's notes.)
      *> SUPPORTING RULES:
      *>   cite.py --check 14.9.51.4 "The result of the execution of a
      *>     WRITE statement specifying record-name-1 and the FROM phrase
      *>     is equivalent to the execution of the following statements
      *>     in the order specified" -> OK §2023:14.9.51.4 GR5 (MOVE, then WRITE)
      *>   cite.py --check 15.66.1 "The type of the function is national"
      *>     -> OK §2023:15.66.1
      *>   cite.py --check 15.66.4 "A character string is returned with
      *>     each alphanumeric character in argument-1 converted to its
      *>     corresponding national coded character set representation"
      *>     -> OK §2023:15.66.4 RV1
      *>   cite.py --check 15.97.1 "National | National" -> OK §2023:15.97.1
      *>     (UPPER-CASE of a national argument is a national function)
      *>   cite.py --check 15.97.4 "A character string with the content
      *>     of argument-1 is returned, with any lowercase letters
      *>     replaced by their corresponding uppercase letters"
      *>     -> OK §2023:15.97.4 RV1 ("CD" has no lowercase letter, so it is
      *>     returned unchanged whatever the case correspondence)
      *>   cite.py --check 14.9.25.4 "alignment and any necessary space
      *>     filling shall take place as defined in 14.6.8"
      *>     -> OK §2023:14.9.25.4 GR6a
      *>   cite.py --check 9.1.13.2 "I-O status = 00. The input-output
      *>     statement is successfully executed and no further
      *>     information is available concerning the input-output
      *>     operation" -> OK §2023:9.1.13.2 GR1
      *> DERIVATION of every .out line:
      *>   W1 00  WRITE NREC FROM NATIONAL-OF("AB") succeeds
      *>   W2 00  WRITE NREC FROM UPPER-CASE(N"CD") succeeds
      *>   R1 [AB  ] 00  the 2-character national value MOVEd to PIC N(4)
      *>                 is left-aligned and space filled (GR5 a))
      *>   R2 [CD  ] 00  likewise
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1W11NF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "L1W11NF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD NF.
       01 NREC PIC N(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT NF
           WRITE NREC FROM FUNCTION NATIONAL-OF("AB")
           DISPLAY "W1 " FS
           WRITE NREC FROM FUNCTION UPPER-CASE(N"CD")
           DISPLAY "W2 " FS
           CLOSE NF
           OPEN INPUT NF
           READ NF AT END DISPLAY "EOF1" END-READ
           DISPLAY "R1 [" NREC "] " FS
           READ NF AT END DISPLAY "EOF2" END-READ
           DISPLAY "R2 [" NREC "] " FS
           CLOSE NF
           GOBACK.
END PROGRAM L1W11NF.
*>--- test
*> id: pb712-write-before-after-page
*> rules: [SR-14.9.51.3-17]
*> portable: unverified
*>---
*> ISO §2023:14.9.51.3 SR17: "The BEFORE and AFTER phrases shall not both be specified if the PAGE phrase is
*> specified." The pair of words is otherwise legal from COBOL-2023 (Annex §2023:E.3.3 item 2) and §2023:14.9.51.4
*> GR25 f) gives it a defined advance; PAGE is the one operand it cannot carry, because GR25 g) and h)
*> position the record "before or after (depending on the phrase used) the device is repositioned to the
*> next logical page" and with both words written there is no phrase to depend on.
*> Rejected at 2023 ONLY — below 2023 the pair itself does not exist, and the introduction gate
*> (COBOL0900, construct write-before-and-after-advancing-2023) answers first with a different code.
*> Its own edition arms are the version-matrix construct row; kb/Work PB712.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB712NEG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb712neg2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 4 LINES.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE "AAAA" TO P-REC.
           WRITE P-REC BEFORE AFTER ADVANCING PAGE.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: write_before_and_after
*> rules: [SR-14.9.51.3-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.51.2 Format 1 — WRITE … BEFORE AFTER ADVANCING … (COBOL-2023, Annex §2023:E.3.3 item 2).
      *> ⛔ THE PRINTED FORMAT WAS MEASURED OFF THE PDF (page 815, printed folio 785): the choice indicators
      *> — the | bars, enclosed by braces — enclose ONLY the two WORDS BEFORE and AFTER; ADVANCING and the
      *> whole operand group sit OUTSIDE them, ONCE. §2023:5.2.6.4: "one or more of the alternatives contained
      *> within the choice indicators shall be specified, but any single alternative shall be specified only
      *> once. … The alternatives may be specified in any order." So the spellings are BEFORE …, AFTER …,
      *> BEFORE AFTER … and AFTER BEFORE … — never two ADVANCING operands (kb/Work PB712; the two-operand
      *> spelling this golden used to carry is now the negative fixture pb712-write-two-advancing-operands).
      *>
      *> EXPECTED VALUES, DERIVED BEFORE THEY WERE MEASURED:
      *>  • §2023:14.9.51.4 GR25a advances the page "the number of lines equal to that value" — ONE advance, of
      *>    the ONE printed operand, however many of the two words precede it. §2023:13.18.34.4 GR7c then increments
      *>    LINAGE-COUNTER by that amount and GR7 d) sets it to 1 at OPEN OUTPUT. So on a 20-line body:
      *>    OPEN 001; BEFORE AFTER ADVANCING 3 -> 004; AFTER BEFORE ADVANCING 2 -> 006; and the CONTROL
      *>    write, a lone BEFORE ADVANCING 3, -> 009. A two-advance reading would read 007 / 011 / 014.
      *>  • §2023:14.9.51.4 GR25 e)/f) place that one advance: e) presents the line BEFORE the page is advanced;
      *>    f) second sentence — "If the AFTER phrase is used and the BEFORE phrase is also used, the printed
      *>    page is advanced … after the line was presented as specified in General rule 25e" — puts the PAIR
      *>    on e)'s side. So the pair presents FIRST, exactly as a lone BEFORE does, and a lone AFTER does not.
      *>    Read back off the medium: the record is on line 001 for the pair, on line 003 for AFTER ADVANCING 2.
      *>  • §2023:14.9.51.4 GR26a + §2023:13.18.34.4 GR7c 4: on a 4-line body from counter 1, the pair's advance of 4
      *>    leaves the counter past the page body, so the end-of-page condition occurs (GR27 b) transfers to
      *>    the AT END-OF-PAGE imperative) and the device is repositioned — EOP, then LINAGE-COUNTER 001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB712WBA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "wba-conf.prt".
           SELECT PAIRF ASSIGN TO "wba-pair.prt".
           SELECT AFTF ASSIGN TO "wba-aft.prt".
           SELECT BACKF ASSIGN TO "wba-pair.prt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT BACK2F ASSIGN TO "wba-aft.prt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT EOPF ASSIGN TO "wba-eop.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 20 LINES.
       01 P-REC PIC X(6).
       FD PAIRF.
       01 Q-REC PIC X(6).
       FD AFTF.
       01 A-REC PIC X(6).
       FD BACKF.
       01 R-REC PIC X(6).
       FD BACK2F.
       01 S-REC PIC X(6).
       FD EOPF LINAGE IS 4 LINES.
       01 E-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 LC PIC 9(3).
       01 ORD PIC 9(3).
       01 HIT PIC 9(3).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
      *>   ── ONE advance for the pair, and the two word orders (§2023:5.2.6.4 "in any order") ──
           OPEN OUTPUT PRTF.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           DISPLAY "OPEN LC=" LC.
           MOVE "AAA" TO P-REC.
           WRITE P-REC BEFORE AFTER ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           DISPLAY "PAIR LC=" LC.
           MOVE "BBB" TO P-REC.
           WRITE P-REC AFTER BEFORE ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           DISPLAY "REVERSED LC=" LC.
           MOVE "CCC" TO P-REC.
           WRITE P-REC BEFORE ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           DISPLAY "BEFORE-ONLY LC=" LC.
           CLOSE PRTF.
      *>   ── GR25 e)/f): the PAIR presents first, a lone AFTER does not ──
           OPEN OUTPUT PAIRF.
           MOVE "DDD" TO Q-REC.
           WRITE Q-REC BEFORE AFTER ADVANCING 2 LINES.
           CLOSE PAIRF.
           OPEN OUTPUT AFTF.
           MOVE "DDD" TO A-REC.
           WRITE A-REC AFTER ADVANCING 2 LINES.
           CLOSE AFTF.
           MOVE 0 TO ORD.
           MOVE 0 TO HIT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT BACKF.
           PERFORM UNTIL HIT > 0 OR EOF-FLAG = "Y"
               READ BACKF
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       ADD 1 TO ORD
                       IF R-REC NOT = SPACES
                           MOVE ORD TO HIT
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE BACKF.
           DISPLAY "PAIR ON LINE=" HIT.
           MOVE 0 TO ORD.
           MOVE 0 TO HIT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT BACK2F.
           PERFORM UNTIL HIT > 0 OR EOF-FLAG = "Y"
               READ BACK2F
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       ADD 1 TO ORD
                       IF S-REC NOT = SPACES
                           MOVE ORD TO HIT
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE BACK2F.
           DISPLAY "AFTER ON LINE=" HIT.
      *>   ── GR26 a) / GR27 b): the pair's one advance can raise end-of-page ──
           OPEN OUTPUT EOPF.
           MOVE "EEE" TO E-REC.
           WRITE E-REC BEFORE AFTER ADVANCING 4 LINES
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF EOPF TO LC.
           DISPLAY "EOP LC=" LC.
           CLOSE EOPF.
           GOBACK.
END PROGRAM PB712WBA.
*>--- test
*> id: write-invalid-key-sequential-org
*> rules: [SR-14.9.51.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.51.3 SR2: "If the organization of the write file is
      *> sequential, format 1 shall be specified." Format 1 of 14.9.51.2
      *> carries no INVALID KEY bracket at all -- only Format 2 (random)
      *> does -- so the phrase is not admissible on a WRITE whose file
      *> has sequential organization, at every edition.
      *> This arm bound through SequentialIoBinder.BindWrite, which never
      *> read writeInvalidKey: the phrase was PARSED, DROPPED, and neither
      *> imperative ran, with no diagnostic at any edition. It is the third
      *> arm of one silent drop -- PB144 screened REWRITE, PB334 READ --
      *> and it hid because the writeInvalidKey sub-rule was consumed by
      *> the KEYED binder only (kb/Work PB691).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB691N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb691n1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "AAAA" TO S-REC
           WRITE S-REC
               INVALID KEY CONTINUE
           END-WRITE
           STOP RUN.
*>--- test
*> id: write-not-invalid-key-sequential-org
*> rules: [SR-14.9.51.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.51.3 SR2, the NOT-alone spelling. Either phrase may be
      *> written first, and the screen names the FIRST written phrase
      *> (ConditionalPhrases.FirstOf, kb/Work PB3830), so a fixture
      *> carrying INVALID KEY alone proves one spelling and leaves the
      *> other unmeasured.
      *> It matters here beyond message wording: NOT INVALID KEY is the
      *> arm with a LIVE meaning on this organization (9.1.14 final rule
      *> item 2 runs it on successful completion), so it is the arm a
      *> --permissive program will actually write (kb/Work PB691).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB691N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb691n2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "AAAA" TO S-REC
           WRITE S-REC
               NOT INVALID KEY CONTINUE
           END-WRITE
           STOP RUN.
*>--- test
*> id: l1c37-write-auto-with-lock
*> rules: [SR-14.9.51.3-22]
*> portable: unverified
*>---
      *> ISO §2023:14.9.51.3 SR22 — WRITE WITH LOCK under LOCK MODE AUTOMATIC
      *> Rule: "If automatic locking has been specified for the write
      *>   file, neither the WITH LOCK phrase nor the WITH NO LOCK
      *>   phrase shall be specified."
      *>   cite.py --check 14.9.51.3 "If automatic locking has been
      *>   specified for the write file, neither the WITH LOCK phrase
      *>   nor the WITH NO LOCK phrase shall be specified"
      *>   -> OK  §2023:14.9.51.3 SR22  (Syntax rules)
      *> The file specifies LOCK MODE IS AUTOMATIC and the WRITE carries
      *> WITH LOCK; everything else is valid (format 2 on a relative file,
      *> SR3), so the only reason to reject is SR22. The lock phrases
      *> are COBOL-2002 introductions, hence no 85 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "L1C37G.REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC.
           05 RDATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN I-O RELF
           MOVE 1 TO RK
           MOVE "R001" TO RDATA
           WRITE RREC WITH LOCK
               INVALID KEY DISPLAY "INVALID"
           END-WRITE
           CLOSE RELF
           STOP RUN.
*>--- test
*> id: l1c37-write-auto-with-no-lock
*> rules: [SR-14.9.51.3-22]
*> portable: unverified
*>---
      *> ISO §2023:14.9.51.3 SR22 — WRITE WITH NO LOCK under LOCK MODE AUTOMATIC
      *> Rule: "If automatic locking has been specified for the write
      *>   file, neither the WITH LOCK phrase nor the WITH NO LOCK
      *>   phrase shall be specified."
      *>   cite.py --check 14.9.51.3 "If automatic locking has been
      *>   specified for the write file, neither the WITH LOCK phrase
      *>   nor the WITH NO LOCK phrase shall be specified"
      *>   -> OK  §2023:14.9.51.3 SR22  (Syntax rules)
      *> The file specifies LOCK MODE IS AUTOMATIC and the WRITE carries
      *> WITH NO LOCK; everything else is valid (format 2 on a relative file,
      *> SR3), so the only reason to reject is SR22. The lock phrases
      *> are COBOL-2002 introductions, hence no 85 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "L1C37H.REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC.
           05 RDATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN I-O RELF
           MOVE 1 TO RK
           MOVE "R001" TO RDATA
           WRITE RREC WITH NO LOCK
               INVALID KEY DISPLAY "INVALID"
           END-WRITE
           CLOSE RELF
           STOP RUN.
*>--- test
*> id: pb909-write-advancing-indexed
*> rules: [SR-14.9.51.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.51.3 SR3: "If the organization of the write file is indexed or relative, format 2 shall
*> be specified." Format 2 prints no ADVANCING and no END-OF-PAGE phrase, so a print-control phrase on an
*> indexed WRITE is a syntax-rule violation - the mirror of SR2, which already lands on COBOL1720. It used
*> to be a COBOL1756 deferral ("print-control phrases are for sequential print files") and a run-unit abort.
*> The rule is the same at every edition. COBOL1720 (kb/Work PB909).
*> The WRITE carries no INVALID KEY phrase: beside ADVANCING (Format 1 only) that phrase could not be
*> syntactically associated with the WRITE at all (14.5.3.3; COBOL2269, kb/Work PB3830 review R1-1),
*> and this case witnesses the organization rule, which only the binder knows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB909NWAI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "pb909nwai.dat"
               ORGANIZATION INDEXED ACCESS MODE DYNAMIC
               RECORD KEY IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(8).
       PROCEDURE DIVISION.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           WRITE IX-REC AFTER ADVANCING 1 LINE
           END-WRITE.
           CLOSE IX-FILE.
           STOP RUN.
*>--- test
*> id: pb347-write-record-of-no-file
*> rules: [SR-14.9.51.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.51.3 syntax rule 5: "Record-name-1 is the name of a logical record in the
*> file section of the data division and may be qualified."
*> WS-REC is a WORKING-STORAGE 01. It is a record description entry but not a logical record OF A FILE,
*> so §2023:14.9.51.3 SR1 - "The write file is the file referenced by file-name-1 or by the file-name
*> associated with record-name-1" - has no file to name. This is the arm that used to draw only the
*> COBOL1756 DEFERRAL WARNING: the compiler announced ITS OWN gap for what is the source's error, and
*> the program compiled.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n7.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WR-KEY   PIC X(3).
           05  WR-DATA  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
           WRITE WS-REC.
           CLOSE IOF.
           STOP RUN.
*>--- test
*> id: pb347-write-refmod-record
*> rules: [SR-14.9.51.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.51.3 syntax rule 5: "Record-name-1 is the name of a logical record in the
*> file section of the data division and may be qualified."
*> A record-name is a user-defined word (§2023:8.3.2.2.25) and §2023:5.2.4 gives that operand type "User-defined
*> word, including qualification and subscripting if needed" - those two decorations and no other.
*> §2023:8.4.3.3.3 SR5 permits reference modification only "anywhere an identifier referencing a data item
*> of class alphanumeric, boolean, or national is permitted", and its NOTE draws the consequence:
*> "where data-name-n is used in a general format or syntax rule, then reference-modification is not
*> permitted". The printed general format writes record-name-1, not identifier-1.
*> Accepted, WRITE IO-REC(1:3) wrote a 3-byte slice as the record.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n4.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
           WRITE IO-REC(1:3).
           CLOSE IOF.
           STOP RUN.
*>--- test
*> id: pb347-write-subordinate-item
*> rules: [SR-14.9.51.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.51.3 syntax rule 5: "Record-name-1 is the name of a logical record in the
*> file section of the data division and may be qualified."
*> A 05 item subordinate to a record is not itself a logical record, so it is not a record-name-1.
*> Accepted, WRITE IR-DATA wrote the 5-byte subordinate item where the 8-byte record belongs.
*> §2023:4.2.2 makes the compile-time indication mandatory for "violations of the general formats and the
*> explicit syntax rules of standard COBOL". The rule is written identically in 1985, 2002 and 2014, so
*> there is no edition gate and every edition rejects. COBOL1757 (kb/Work PB347).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB347N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "pb347n3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05  IR-KEY   PIC X(3).
           05  IR-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAA" TO IR-KEY.
           MOVE "aaaaa" TO IR-DATA.
           WRITE IR-DATA.
           CLOSE IOF.
           STOP RUN.
