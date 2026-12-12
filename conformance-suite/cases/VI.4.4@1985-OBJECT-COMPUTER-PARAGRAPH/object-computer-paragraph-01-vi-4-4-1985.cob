      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_4_4_2
      *> rules: [1985-FMT-VI.4.4.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.2 (THE OBJECT-COMPUTER PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ-1
           MEMORY SIZE 4096 WORDS
           PROGRAM COLLATING SEQUENCE IS REV-SEQ.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A > WS-B
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A BEFORE B".
           EXIT PROGRAM.
       END PROGRAM OBJCMP.
      *>--- test
      *> id: 1985-GR-VI_4_4_4-1
      *> rules: [1985-GR-VI.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.4.4.4 GR1 (THE OBJECT-COMPUTER PARAGRAPH): "The
      *> computer-name may provide a means for identifying equipment
      *> configuration, in which case the computer-name and its implied
      *> configuration are specified by each implementor. The
      *> configuration definition contains specific information
      *> concerning the memory size. The implementor defines what is to
      *> be done if the subset specified by the user is less than the
      *> minimum configuration required for running the object program."
      *> The rule asks nothing a compiler could fail: it leaves the
      *> names, the configuration and the undersized-subset action to
      *> the implementor. WiseOwl names no equipment configuration
      *> (docs/CONFORMANCE.md section 7, DOC-A.1-127: any computer-name
      *> is accepted and identifies nothing; one object computer), so
      *> the observable obligation is that an arbitrary computer-name,
      *> with a MEMORY SIZE of one word (far below any minimum
      *> configuration), is accepted and the program runs as written.
      *> A compiler that refused the name or the size would fail this
      *> test (kb/Work PB5373 class 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-SOURCE-9.
       OBJECT-COMPUTER. NO-SUCH-MACHINE-0
           MEMORY SIZE 1 WORDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO WS-A.
           MOVE WS-A TO WS-A-E
           DISPLAY "SIZE " WS-A-E.
           EXIT PROGRAM.
       END PROGRAM OBJCNAME.
      *>--- test
      *> id: g85_f06_01
      *> rules: [1985-GR-VI.4.4.4-2, 1985-GR-VI.4.4.4-5, 1985-GR-VI.4.4.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.4 GR5 - PROGRAM COLLATING SEQUENCE IS REV makes
      *>   the alphabet REV the program collating sequence. By
      *>   §1985:VI.4.5.4 GR4d, "Z" is position 1, "B" 2, "A" 3, "K"
      *>   and "Q" (ALSO) share position 4, and every other character
      *>   follows in native order: Z < B < A < K = Q < the rest.
      *> §1985:VI.4.4.4 GR7 - that sequence decides
      *>   (a) the relation conditions (A > B, Z < A, K = Q);
      *>   (b) the condition-name condition AC-RANGE (VALUE "A" THRU
      *>       "C": under REV "B" lies below "A", so it is NOT in the
      *>       range; native order would put it inside);
      *>   (c) the comparison the CONTROL clause implies: equality of
      *>       control data items follows the relation-condition rules
      *>       (§1985:XIII.4.3.4 GR6a), so WS-CTL changing from "K" to
      *>       "Q" (one position) is NOT a control break and no CF
      *>       line follows "C GEN Q"; "Q" to "Z" is a break, so one
      *>       CF line follows "C GEN Z"; TERMINATE presents the
      *>       control footing once more (§1985:XIII.3.20.4 GR6).
      *> §1985:VI.4.4.4 GR2 - the contained program G85F0601I has no
      *>   OBJECT-COMPUTER paragraph; the container's clause applies
      *>   to it, so its own comparisons give the same answers.
      *> A leg fails if a comparison falls back to native order (the
      *> YES lines read NO, the NO lines read YES, a CF line follows
      *> "C GEN Q") or if the contained program does not inherit the
      *> sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0601.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT C-RPT-FILE ASSIGN TO G85F01R.
       DATA DIVISION.
       FILE SECTION.
       FD  C-RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS C-RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       01  WS-Z PIC X VALUE "Z".
       01  WS-K PIC X VALUE "K".
       01  WS-Q PIC X VALUE "Q".
       01  WS-L PIC X.
           88  AC-RANGE VALUE "A" THRU "C".
       01  WS-CTL PIC X.
       REPORT SECTION.
       RD  C-RPT
           CONTROL IS WS-CTL
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15.
       01  C-DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-CTL.
       01  C-CF TYPE IS CONTROL FOOTING WS-CTL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "BREAK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       C-USE SECTION.
           USE BEFORE REPORTING C-CF.
       C-USE-P.
           DISPLAY "C CF".
       END DECLARATIVES.
       P-MAIN SECTION.
       P-MAIN-P.
           IF WS-A > WS-B
               DISPLAY "OUTER A>B YES"
           ELSE
               DISPLAY "OUTER A>B NO".
           IF WS-Z < WS-A
               DISPLAY "OUTER Z<A YES"
           ELSE
               DISPLAY "OUTER Z<A NO".
           IF WS-K = WS-Q
               DISPLAY "OUTER K=Q YES"
           ELSE
               DISPLAY "OUTER K=Q NO".
           MOVE "B" TO WS-L.
           IF AC-RANGE
               DISPLAY "OUTER B IN A-C YES"
           ELSE
               DISPLAY "OUTER B IN A-C NO".
           MOVE "C" TO WS-L.
           IF AC-RANGE
               DISPLAY "OUTER C IN A-C YES"
           ELSE
               DISPLAY "OUTER C IN A-C NO".
           OPEN OUTPUT C-RPT-FILE.
           INITIATE C-RPT.
           MOVE "K" TO WS-CTL.
           DISPLAY "C GEN K".
           GENERATE C-DET.
           MOVE "Q" TO WS-CTL.
           DISPLAY "C GEN Q".
           GENERATE C-DET.
           MOVE "Z" TO WS-CTL.
           DISPLAY "C GEN Z".
           GENERATE C-DET.
           DISPLAY "C TERMINATE".
           TERMINATE C-RPT.
           CLOSE C-RPT-FILE.
           CALL "G85F0601I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0601I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IA PIC X VALUE "A".
       01  WS-IB PIC X VALUE "B".
       01  WS-IZ PIC X VALUE "Z".
       01  WS-M PIC X.
           88  AC-RANGE-I VALUE "A" THRU "C".
       PROCEDURE DIVISION.
       P-INNER.
           IF WS-IA > WS-IB
               DISPLAY "INNER A>B YES"
           ELSE
               DISPLAY "INNER A>B NO".
           IF WS-IZ < WS-IA
               DISPLAY "INNER Z<A YES"
           ELSE
               DISPLAY "INNER Z<A NO".
           MOVE "B" TO WS-M.
           IF AC-RANGE-I
               DISPLAY "INNER B IN A-C YES"
           ELSE
               DISPLAY "INNER B IN A-C NO".
           EXIT PROGRAM.
       END PROGRAM G85F0601I.
       END PROGRAM G85F0601.
      *>--- test
      *> id: g85_f04_02
      *> rules: [1985-GR-VI.4.4.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.4.4.4 GR3 - "When the OBJECT-COMPUTER paragraph is not
      *> specified and the program is not contained within a program
      *> including an OBJECT-COMPUTER paragraph, the object computer is
      *> defined by the implementor." WiseOwl defines one object computer,
      *> the .NET runtime the program is compiled for (docs/conformance
      *> DOC-A.1-127). The obligation a compiler can fail: a program with
      *> no OBJECT-COMPUTER paragraph (here no Environment Division at
      *> all), and a program contained in it that has none either, both
      *> translate and run as written. A compiler that demanded the
      *> paragraph, or failed to run the contained program, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0402.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC 99 VALUE 7.
       01  W-A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO W-A.
           MOVE W-A TO W-A-E
           DISPLAY "OUTER " W-A-E.
           CALL "G85F0402I".
           DISPLAY "BACK".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0402I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-B PIC 99 VALUE 30.
       01  W-B-E PIC Z9.
       PROCEDURE DIVISION.
       INNER-PARA.
           SUBTRACT 4 FROM W-B.
           MOVE W-B TO W-B-E
           DISPLAY "INNER " W-B-E.
           EXIT PROGRAM.
       END PROGRAM G85F0402I.
       END PROGRAM G85F0402.
      *>--- test
      *> id: g85_f06_02
      *> rules: [1985-GR-VI.4.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.4.4.4 GR4 - the OBJECT-COMPUTER paragraph is
      *>   specified with no object-computer-entry (the format of
      *>   §1985:VI.4.4.2 brackets the whole entry, computer-name
      *>   included); the object computer is then the implementor's.
      *>   The program must translate and run: the paragraph header
      *>   alone is a complete OBJECT-COMPUTER paragraph.
      *> A leg fails if the bare header is refused or if the program
      *> does not run to its last DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0602.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3) VALUE 40.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           ADD 2 TO WS-N.
           DISPLAY "OBJECT-COMPUTER HEADER ONLY".
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           EXIT PROGRAM.
       END PROGRAM G85F0602.
      *>--- test
      *> id: g85_bf07_01
      *> rules: [1985-GR-VI.4.4.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.4 GR6 - no PROGRAM COLLATING SEQUENCE clause, so
      *> the program collating sequence is the native one: "If the
      *> PROGRAM COLLATING SEQUENCE clause is not specified, the program
      *> collating sequence is the native collating sequence."
      *> The OBJECT-COMPUTER paragraph is written, with no clause.
      *> The native sequence is the implementor's: WiseOwl documents it
      *> as code-unit order (docs/CONFORMANCE.md DOC-A.1-8).
      *> REL legs (§1985:VI.4.4.4 GR7a, the program sequence decides a
      *> nonnumeric relation condition): "a"(X61) > "B"(X42) and
      *> "0"(X30) < "A"(X41) are TRUE in code-unit order (both FALSE in
      *> EBCDIC, so a non-native default fails them).
      *> SORT legs (§1985:VI.4.4.4 GR8, §1985:XI.4.4.4 GR5b): SORT with
      *> no COLLATING SEQUENCE phrase takes the program sequence, here
      *> native: keys "a" "B" "0" return 0 B a. The second SORT names
      *> ALPHABET NAT IS NATIVE (§1985:VI.4.5.4 GR4b) in its phrase
      *> (§1985:XI.4.4.4 GR5a); the two orders must agree whatever the
      *> native sequence is, so S1 = S2 fails if the default is not
      *> the native sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0701.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "BF0701WK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(3) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       01  C-LOW-A PIC X VALUE "a".
       01  C-UP-A PIC X VALUE "A".
       01  C-UP-B PIC X VALUE "B".
       01  C-ZERO PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           IF C-LOW-A > C-UP-B
               DISPLAY "REL1=T"
           ELSE
               DISPLAY "REL1=F".
           IF C-ZERO < C-UP-A
               DISPLAY "REL2=T"
           ELSE
               DISPLAY "REL2=F".
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "S1=" RESULT-LINE.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "S2=" RESULT-LINE.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "a" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "0" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       END PROGRAM G85BF0701.
      *>--- test
      *> id: 1985-GR-VI_4_4_4-8
      *> rules: [1985-GR-VI.4.4.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.4 GR8 (THE OBJECT-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS REVSEQ.
       SPECIAL-NAMES.
           ALPHABET REVSEQ IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "C" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           DISPLAY SKEY.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           DISPLAY SKEY.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           DISPLAY SKEY.
       END PROGRAM COLSEQ.
      *>--- test
      *> id: g85_bf07_02
      *> rules: [1985-GR-VI.4.4.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.4 GR8 - "The program collating sequence established
      *> in the OBJECT-COMPUTER paragraph is applied to any nonnumeric
      *> merge or sort keys unless the COLLATING SEQUENCE phrase is
      *> specified in the respective SORT or MERGE statement."
      *> The program sequence is REVSEQ (§1985:VI.4.4.4 GR5), the
      *> alphabet "C" "B" "A": C < B < A, every other character after
      *> them (§1985:VI.4.5.4 GR4d). NAT is the native sequence
      *> (code-unit order, docs/CONFORMANCE.md DOC-A.1-8): A < B < C.
      *> S1 - SORT, no phrase: program sequence, keys A B C return CBA.
      *> S2 - SORT with COLLATING SEQUENCE IS NAT: the phrase wins, ABC.
      *> M1 - MERGE, no phrase, of BF0702A (C A) and BF0702B (B), each
      *>   in REVSEQ order: program sequence, CBA. Merged under native
      *>   order the heads C/B give B first: BCA, so the leg can fail.
      *> M2 - MERGE with COLLATING SEQUENCE IS NAT of BF0702C (A C) and
      *>   BF0702D (B), each in native order: ABC (under REVSEQ the
      *>   heads A/B give B first: BAC). §1985:XI.4.1.4 GR6 makes a
      *>   merge of unordered input undefined, so every input file is
      *>   written in the order its MERGE statement names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0702.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS REVSEQ.
       SPECIAL-NAMES.
           ALPHABET REVSEQ IS "C" "B" "A"
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "BF0702WK".
           SELECT IN-A ASSIGN TO "BF0702A".
           SELECT IN-B ASSIGN TO "BF0702B".
           SELECT IN-C ASSIGN TO "BF0702C".
           SELECT IN-D ASSIGN TO "BF0702D".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC.
           05  SKEY PIC X.
       FD  IN-A.
       01  A-REC PIC X.
       FD  IN-B.
       01  B-REC PIC X.
       FD  IN-C.
       01  C-REC PIC X.
       FD  IN-D.
       01  D-REC PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(3) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SKEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "S1=" RESULT-LINE.
           SORT SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "S2=" RESULT-LINE.
           OPEN OUTPUT IN-A IN-B IN-C IN-D.
           MOVE "C" TO A-REC.
           WRITE A-REC.
           MOVE "A" TO A-REC.
           WRITE A-REC.
           MOVE "B" TO B-REC.
           WRITE B-REC.
           MOVE "A" TO C-REC.
           WRITE C-REC.
           MOVE "C" TO C-REC.
           WRITE C-REC.
           MOVE "B" TO D-REC.
           WRITE D-REC.
           CLOSE IN-A IN-B IN-C IN-D.
           MERGE SFILE ON ASCENDING KEY SKEY
               USING IN-A IN-B
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "M1=" RESULT-LINE.
           MERGE SFILE ON ASCENDING KEY SKEY
               COLLATING SEQUENCE IS NAT
               USING IN-C IN-D
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "M2=" RESULT-LINE.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "A" TO SKEY.
           RELEASE SREC.
           MOVE "B" TO SKEY.
           RELEASE SREC.
           MOVE "C" TO SKEY.
           RELEASE SREC.
       OUT-PROC SECTION.
       OUT-PARA.
           MOVE SPACES TO RESULT-LINE.
           MOVE 0 TO IX.
           MOVE "N" TO EOF-FLAG.
           PERFORM RET-PARA UNTIL EOF-FLAG = "Y".
           GO TO OUT-EXIT.
       RET-PARA.
           RETURN SFILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               ADD 1 TO IX
               MOVE SKEY TO RESULT-LINE (IX:1).
       OUT-EXIT.
           EXIT.
       END PROGRAM G85BF0702.
      *>--- test
      *> id: pb5804_interface_id_repository_as_computer_names_85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-VI.4.4.3-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5804. "Computer-name is a system-name."
      *> (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1). INTERFACE-ID and
      *> REPOSITORY are reserved from COBOL-2002, not by 1985
      *> (§1985:IV.4.2.2.1.3 bars only a reserved word from a
      *> system-name), so at 85 each is a legal computer-name: the
      *> SOURCE-COMPUTER name is INTERFACE-ID and the OBJECT-COMPUTER
      *> name is REPOSITORY. A leg fails if either paragraph ends at the
      *> word (INTERFACE-ID opened an interface definition, COBOL5506;
      *> REPOSITORY opened the 2002 paragraph, COBOL0900), or if the
      *> program does not run and print DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5804B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. INTERFACE-ID.
       OBJECT-COMPUTER. REPOSITORY.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5804_later_reserved_words_as_computer_names_85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-VI.4.4.3-1, 1985-SR-XVI.2.2.3-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5804. "Computer-name is a system-name."
      *> (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1,
      *> §1985:XVI.2.2.3 SR1), and §1985:IV.4.2.2.1.2: "A system-name is a COBOL word which
      *> is used to communicate with the operating environment". A
      *> reserved word "must not appear in the programs as user-defined
      *> words or system-names" (§1985:IV.4.2.2.1.3), and CLASS-ID and
      *> FUNCTION-ID are reserved from COBOL-2002, not by 1985, so at
      *> 85 each is a legal computer-name. The OBJECT-COMPUTER entry
      *> goes on to the Segmentation clause SEGMENT-LIMIT, so the name
      *> must be read as the name and the clause as its clause.
      *> A leg fails if either paragraph ends at the word (it used to
      *> open a class or function definition, COBOL5506), or if the
      *> program does not run and print DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5804A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. CLASS-ID.
       OBJECT-COMPUTER. FUNCTION-ID
           SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_4_4_3-1
      *> rules: [1985-SR-VI.4.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.4.4.3 SR1 (THE OBJECT-COMPUTER PARAGRAPH). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL7654 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. "COMP-X".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb6714-hyphen-ended-computer-name-85
      *> rules: [1985-SR-VI.4.4.3-1, 1985-SR-IV.4.2.2.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - §1985:IV.4.2.2.1: "the hyphen may not appear as the first or last character in such words".
      *> The lexer cuts A- into A and a hyphen; the refusal is the word's (COBOL2773), once, and the parse's
      *> death at the period after the cut hyphen is its consequence, never a second report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714HY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. A-.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
