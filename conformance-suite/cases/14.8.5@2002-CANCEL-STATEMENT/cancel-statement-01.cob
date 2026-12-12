      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2can06_three_operand_forms
      *> rules: [2002-FMT-14.8.5.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.5.1 - CANCEL takes identifier-1, literal-1 or
      *> program-prototype-name-1, repeated ("..."). One CANCEL statement
      *> here names all three alternatives: identifier-1 WA (holding
      *> "G2CN6A"), literal-1 "G2CN6B" and program-prototype-name-1
      *> G2CN6C (a prototype in the REPOSITORY paragraph). A second
      *> statement repeats one alternative (identifier-1 twice).
      *> §2002:14.8.5.3 GR1 identifies the program by "the content of the
      *> data item referenced by identifier-1", "the value of literal-1"
      *> or "program-prototype-name-1"; GR3: a program canceled and
      *> called again "is in its initial state", so each counter restarts.
      *> Each subprogram counts its activations in working storage
      *> (VALUE 0). Derived lines:
      *>   call A, B, C twice:             A=1 B=1 C=1 A=2 B=2 C=2
      *>   CANCEL WA "G2CN6B" G2CN6C, call: A=1 B=1 C=1
      *>   CANCEL WA WB, call A and B:      A=1 B=1
      *>   call C (not canceled):          C=2
      *> Fails if: any of the three operand forms (or the repetition) is
      *> refused at 2002, or a CANCEL through it does not restore the
      *> initial state (A=2, B=2 or C=2 where 1 is derived), or the last
      *> CANCEL reaches C (C=1 on the last line).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN6C IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM G2CN6C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN6M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM G2CN6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(6) VALUE "G2CN6A".
       01 WB PIC X(6) VALUE "G2CN6B".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CN6A"
           CALL "G2CN6B"
           CALL G2CN6C
           CALL "G2CN6A"
           CALL "G2CN6B"
           CALL G2CN6C
           CANCEL WA "G2CN6B" G2CN6C
           CALL "G2CN6A"
           CALL "G2CN6B"
           CALL G2CN6C
           CANCEL WA WB
           CALL "G2CN6A"
           CALL "G2CN6B"
           CALL G2CN6C
           STOP RUN.
       END PROGRAM G2CN6M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN6A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT
           DISPLAY "A=" CNT
           GOBACK.
       END PROGRAM G2CN6A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN6B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT
           DISPLAY "B=" CNT
           GOBACK.
       END PROGRAM G2CN6B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT
           DISPLAY "C=" CNT
           GOBACK.
       END PROGRAM G2CN6C.
      *>--- test
      *> id: g2-cancel-cd-identifier-initial-state
      *> rules: [2002-GR-14.8.5.3-1, 2002-GR-14.8.5.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR1 - "The program to be canceled is identified
      *> by one of the following: a) the content of the data item
      *> referenced by identifier-1, b) the value of literal-1". Here
      *> identifier-1 is PN, an alphanumeric item of a CD record
      *> (§2002:14.8.5.2 SR1), and WN, a working-storage item; the
      *> literal form closes the run.
      *> §2002:14.8.5.3 GR3 - "If the program referenced by a
      *> successfully executed CANCEL statement in a run unit is
      *> subsequently called in that run unit, that program is in its
      *> initial state", and §2002:14.5.2.1.2.1 places in the initial
      *> state "The internal data described in the working-storage
      *> section, local-storage section, and communication section".
      *> G2CAN1S counts its activations in CNT (working-storage) and in
      *> SN (communication section, VALUE 7, allowed in the first
      *> redefinition of an input CD record: §2002:A.1.2.2 SR5), and
      *> changes SV (VALUE "ORIG") to "CHGD" on every activation.
      *>  call, call            -> C=ORIG 008 1, C=CHGD 009 2
      *>  CANCEL PN (CD item), call       -> C=ORIG 008 1
      *>  CANCEL WN (WS item), call, call -> C=ORIG 008 1, C=CHGD 009 2
      *>  CANCEL "G2CAN1S", call          -> C=ORIG 008 1
      *> Why each leg can fail: a CANCEL whose identifier is resolved
      *> by its name rather than its content, a CD record item not
      *> readable as identifier-1, or an initial state that resets the
      *> working-storage but leaves the communication section in its
      *> last-used state (SV and SN would read CHGD and 010).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC X(7) VALUE "G2CAN1S".
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC.
          05 PN     PIC X(7).
          05 FILLER PIC X(80).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "G2CAN1S" TO PN.
           CALL "G2CAN1S".
           CALL "G2CAN1S".
           CANCEL PN.
           CALL "G2CAN1S".
           CANCEL WN.
           CALL "G2CAN1S".
           CALL "G2CAN1S".
           CANCEL "G2CAN1S".
           CALL "G2CAN1S".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAN1S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CDS FOR INPUT
           SYMBOLIC QUEUE IS SQS.
       01 SREC.
          05 SV     PIC X(4) VALUE "ORIG".
          05 SN     PIC 9(3) VALUE 7.
          05 FILLER PIC X(80).
       PROCEDURE DIVISION.
       M1.
           ADD 1 TO CNT.
           ADD 1 TO SN.
           DISPLAY "C=" SV " " SN " " CNT.
           MOVE "CHGD" TO SV.
           GOBACK.
       END PROGRAM G2CAN1S.
       END PROGRAM G2CAN01.
      *>--- test
      *> id: g2can01_zero_length_identifier
      *> rules: [2002-GR-14.8.5.3-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR12 -- "If identifier-1 references a
      *> zero-length item, the CANCEL statement has no effect."
      *> §2002:8.5.4: a zero-length item is "A group data item
      *> containing only a variable-occurrence data item in which the
      *> number of occurrences is zero". G (working storage) and CG (in
      *> the record under an output CD) are such groups at 0 occurrences.
      *> §2002:8.6.5: G2K1H (neither INITIAL nor RECURSIVE) has its
      *> data "in the last-used state on other than the first
      *> activation"; §2002:14.8.5.3 GR3: after a successful CANCEL the
      *> next CALL finds it "in its initial state". G2K1H counts calls.
      *>   CALL                                   H=0001
      *>   CANCEL G   (0 occurrences: no effect)  CALL  H=0002
      *>   CANCEL CG  (CD record, 0 occ.: none)   CALL  H=0003
      *>   CANCEL QN  (CD item holding the name)  CALL  H=0001
      *>   CALL                                   H=0002
      *>   CANCEL G   (5 occurrences "G2K1H")     CALL  H=0001
      *> The last two CANCELs are the controls: the same operands with
      *> a length do cancel. Fails if a zero-length CANCEL cancels
      *> (H=0001 on line 2 or 3) or raises an error. COBOL0903
      *> (obsolete communication facility, §2002:G.2) is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2K1M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 E PIC X OCCURS 0 TO 8 DEPENDING ON N.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CDREC.
          02 QN PIC X(8).
          02 M PIC 9.
          02 CG.
             03 CE PIC X OCCURS 0 TO 8 DEPENDING ON M.
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2K1H"
           MOVE 0 TO N
           CANCEL G
           CALL "G2K1H"
           MOVE 0 TO M
           CANCEL CG
           CALL "G2K1H"
           MOVE "G2K1H" TO QN
           CANCEL QN
           CALL "G2K1H"
           CALL "G2K1H"
           MOVE 5 TO N
           MOVE "G2K1H" TO G
           CANCEL G
           CALL "G2K1H"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2K1H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       H1.
           ADD 1 TO K
           DISPLAY "H=" K
           GOBACK.
       END PROGRAM G2K1H.
       END PROGRAM G2K1M.
      *>--- test
      *> id: g2-cancel-program-name-scope
      *> rules: [2002-GR-14.8.5.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR2 - "The program-name is used by the runtime
      *> system to locate the program according to the rules specified
      *> in 8.4.5, Scope of names, and 8.4.5.2, Scope of program-names."
      *> Each leg cancels a program reached by one 8.4.5.2 rule, and the
      *> next CALL shows the program in its initial state
      *> (§2002:14.8.5.3 GR3), so a CANCEL that located no program would
      *> leave the counter at its last value.
      *>  rule 1 (not common, directly contained): G2CAN02 cancels its
      *>    own G2CN2D               -> D=1 D=2 D=1
      *>  rule 1, scope choosing between two programs of one name: a
      *>    second outermost program G2CN2X contains its own non-common
      *>    G2CN2D (names need be unique only "within that outermost
      *>    program", 8.4.5.2). G2CN2X's CALL reaches its own G2CN2D, and
      *>    G2CAN02's CANCEL "G2CN2D" reaches only G2CAN02's G2CN2D, so
      *>    G2CN2X's G2CN2D keeps its last-used state
      *>                             -> XD=6 before the D lines, XD=7
      *>    after them (a run-unit-wide CANCEL would print XD=6 again)
      *>  rule 2 (common, directly contained): G2CN2C, a sibling
      *>    contained in the same containing program, cancels G2CN2B
      *>                             -> B=1 B=2 B=1
      *>  rule 3 (outermost program): G2CAN02 cancels the separately
      *>    written outermost G2CN2H by an identifier holding its name
      *>                             -> H=1 H=2 H=1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HN PIC X(6) VALUE "G2CN2H".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CN2X".
           CALL "G2CN2D".
           CALL "G2CN2D".
           CANCEL "G2CN2D".
           CALL "G2CN2D".
           CALL "G2CN2X".
           CALL "G2CN2C".
           CALL "G2CN2H".
           CALL "G2CN2H".
           CANCEL HN.
           CALL "G2CN2H".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2B IS COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MB.
           ADD 1 TO N.
           DISPLAY "B=" N.
           GOBACK.
       END PROGRAM G2CN2B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2C.
       PROCEDURE DIVISION.
       MC.
           CALL "G2CN2B".
           CALL "G2CN2B".
           CANCEL "G2CN2B".
           CALL "G2CN2B".
           GOBACK.
       END PROGRAM G2CN2C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MD.
           ADD 1 TO N.
           DISPLAY "D=" N.
           GOBACK.
       END PROGRAM G2CN2D.
       END PROGRAM G2CAN02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MH.
           ADD 1 TO N.
           DISPLAY "H=" N.
           GOBACK.
       END PROGRAM G2CN2H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2X.
       PROCEDURE DIVISION.
       MX.
           CALL "G2CN2D".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CN2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MXD.
           ADD 1 TO N.
           DISPLAY "XD=" N.
           GOBACK.
       END PROGRAM G2CN2D.
       END PROGRAM G2CN2X.
      *>--- test
      *> id: g2can05_call_on_overflow_after_cancel
      *> rules: [2002-GR-14.8.5.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR6 - "A logical relationship to a canceled
      *> program is established only by execution of a subsequent CALL
      *> statement referencing that program". The CALL here is the
      *> 2002 format 1 CALL ... ON OVERFLOW (archaic: §2002:14.8.4.1),
      *> which 2023 deleted. G2CNO5S counts its activations in CNT.
      *>   CALL, CALL                         C=1  C=2
      *>   CANCEL, CANCEL again (GR7: no action, no relationship)
      *>   CALL "G2CNO5S" ON OVERFLOW         C=1  (re-established in
      *>        its initial state, §2002:14.8.5.3 GR3; ON OVERFLOW
      *>        ignored, §2002:14.8.4.3 GR3h)
      *>   CALL PN ON OVERFLOW                C=2  (the relationship the
      *>        ON OVERFLOW CALL established persists: last-used state,
      *>        §2002:8.6.5)
      *>   CANCEL, CALL "G2CNO5X" ON OVERFLOW OVF (no such program:
      *>        EC-PROGRAM-NOT-FOUND, §2002:14.8.4.3 GR3; control to
      *>        imperative-statement-1, §2002:14.8.4.3 GR3g.1); that
      *>        CALL references another program, establishing nothing
      *>   CALL "G2CNO5S" ON OVERFLOW         C=1
      *> Fails if CANCEL does not end the relationship (C=3), if a
      *> CALL ... ON OVERFLOW does not re-establish it or runs its
      *> imperative statement on success (OVF after a C= line), or if
      *> the format 1 CALL is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNO5M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(7) VALUE "G2CNO5S".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CNO5S"
           CALL "G2CNO5S"
           CANCEL "G2CNO5S"
           CANCEL "G2CNO5S"
           CALL "G2CNO5S" ON OVERFLOW DISPLAY "OVF" END-CALL
           CALL PN ON OVERFLOW DISPLAY "OVF" END-CALL
           CANCEL PN
           CALL "G2CNO5X" ON OVERFLOW DISPLAY "OVF" END-CALL
           CALL "G2CNO5S" ON OVERFLOW DISPLAY "OVF" END-CALL
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNO5S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT
           DISPLAY "C=" CNT
           GOBACK.
       END PROGRAM G2CNO5S.
       END PROGRAM G2CNO5M.
      *>--- test
      *> id: g2can07_cancel_active_report_close
      *> rules: [2002-GR-14.8.5.3-9]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5685 - §2002:14.8.5.3 GR9 (§2023:14.9.5.4 GR9): "During
      *> execution of a CANCEL statement, an implicit CLOSE statement without
      *> any optional phrases is executed for each file-name associated with an
      *> internal file connector that is open in the program referenced in the
      *> CANCEL statement". §2002:14.8.6.3 GR5 (§2023:14.9.6.4 GR5): "If any
      *> report is in the active state, the CLOSE statement for that file is
      *> completed and the EC-REPORT-NOT-TERMINATED exception condition is set
      *> to exist". The subprogram opens its report file RPT, INITIATEs and
      *> GENERATEs R-1 (the report is active) and returns without TERMINATE;
      *> its other file F1 is written. CANCEL "SUB" closes both files, so the
      *> condition exists after CANCEL, checking being enabled for the unit
      *> (a nonfatal condition: the run unit goes on). The CANCEL's close of
      *> F1 completes first, so the main program reads F1's record back.
      *> EXPECTED (derived): S=0000 (both statuses), ES0 blank (no condition
      *> after the CALL), ES1=EC-REPORT-NOT-TERMINATED after the CANCEL, and
      *> M1=00 HELLO.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNR7M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "g2can07a.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS MS1.
       DATA DIVISION.
       FILE SECTION.
       FD M1.
       01 MR1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 MS1 PIC XX.
       01 ES  PIC X(31).
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CNR7S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "G2CNR7S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNR7S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2can07r.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "g2can07a.dat"
               ORGANIZATION SEQUENTIAL SHARING WITH NO OTHER
               FILE STATUS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD F1.
       01 R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 RS  PIC XX.
       01 FS1 PIC XX.
       01 SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS SRC.
       PROCEDURE DIVISION.
       S1.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           DISPLAY "S=" RS FS1
           GOBACK.
       END PROGRAM G2CNR7S.
       END PROGRAM G2CNR7M.
      *>--- test
      *> id: g2can03_numeric_identifier_refused
      *> rules: [2002-SR-14.8.5.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.2 SR1 - "Identifier-1 shall be defined as an
      *> alphanumeric or national data item". WN is a numeric
      *> working-storage item and MC is the MESSAGE COUNT item of an
      *> input CD, which §2002:A.1.2.3 GR2k describes as "an integer
      *> of 6 digits, without an operational sign": both are
      *> numeric, so each CANCEL is refused at its line. A compiler
      *> that resolved the CANCEL target by the item's content without
      *> a class screen (the silent no-op) accepts this program.
      *> COBOL0903 (the obsolete communication facility) is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC 9(7) VALUE 1.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS QN
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL WN
           CANCEL MC
           STOP RUN.
      *>--- test
      *> id: g2can02_alnum_national_targets
      *> rules: [2002-SR-14.8.5.2-1, 2002-SR-14.8.5.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.2 SR1 - "Identifier-1 shall be defined as an
      *> alphanumeric or national data item": WN (PIC N, national) and
      *> PN (alphanumeric, in the record of an input CD) and WA
      *> (alphanumeric, working storage) are each accepted as
      *> identifier-1.
      *> §2002:14.8.5.2 SR2 - "Literal-1 shall be an alphanumeric or
      *> national literal": N"G2CNL2S" (national) and "NOSUCH2"
      *> (alphanumeric) are each accepted as literal-1.
      *> Each accepted form must also CANCEL: §2002:14.8.5.3 GR3 puts
      *> the next-called program "in its initial state", and
      *> §2002:8.6.5 leaves it "in the last-used state on other than
      *> the first activation" otherwise. G2CNL2S counts its calls:
      *>   CALL, CALL                          C=1, C=2
      *>   CANCEL WN (national identifier)     CALL C=1, CALL C=2
      *>   CANCEL N"G2CNL2S" (national lit.)   CALL C=1, CALL C=2
      *>   CANCEL PN (CD record alphanumeric)  CALL C=1, CALL C=2
      *>   CANCEL WA "NOSUCH2" (GR7: no-op)    CALL C=1
      *> Fails if a national or CD-record operand is refused, or if a
      *> CANCEL through it is a silent no-op (C=3 where C=1 is
      *> derived). COBOL0903 (the obsolete communication facility)
      *> is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNL2M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(7) VALUE "G2CNL2S".
       01 WN PIC N(7) VALUE N"G2CNL2S".
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC.
          05 PN     PIC X(7).
          05 FILLER PIC X(80).
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CNL2S"
           CALL "G2CNL2S"
           CANCEL WN
           CALL "G2CNL2S"
           CALL "G2CNL2S"
           CANCEL N"G2CNL2S"
           CALL "G2CNL2S"
           CALL "G2CNL2S"
           MOVE "G2CNL2S" TO PN
           CANCEL PN
           CALL "G2CNL2S"
           CALL "G2CNL2S"
           CANCEL WA "NOSUCH2"
           CALL "G2CNL2S"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNL2S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT
           DISPLAY "C=" CNT
           GOBACK.
       END PROGRAM G2CNL2S.
       END PROGRAM G2CNL2M.
      *>--- test
      *> id: g2can04_numeric_literal_refused
      *> rules: [2002-SR-14.8.5.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.5.2 SR2 - "Literal-1 shall be an alphanumeric or
      *> national literal". 1234567 is a numeric literal, so the
      *> CANCEL is refused at its line; a compiler that took the
      *> literal's digits as a program-name accepts this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNX4.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL 1234567
           STOP RUN.
