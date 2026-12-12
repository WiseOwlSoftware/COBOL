      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2lct04_linage_counter_format_forms
      *> rules: [2002-FMT-8.4.2.13.1, 2002-SR-8.4.2.13.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.1 - LINAGE-COUNTER [ {IN|OF} file-name-1 ]: the
      *> three forms (bare, IN, OF; printed page 100, the qualifier in
      *> brackets) are each written below.
      *> §2002:8.4.2.13.2 SR3 - "Qualification requirements for
      *> LINAGE-COUNTER are defined by 8.4.1.1, Qualification", whose
      *> §2002:8.4.1.1.2 SR6 makes qualification required only "if more
      *> than one file description entry containing a LINAGE clause has
      *> been specified in the source element". G2LCT04 specifies two, so
      *> it qualifies; G2LCT04B specifies one, so the bare form is legal.
      *> Values (§2002:13.16.32.3 GR7): OPEN OUTPUT sets the counter to
      *> one (GR7d), a WRITE without ADVANCING adds one (GR7c3), WRITE
      *> AFTER ADVANCING 2 LINES adds two (GR7c2); each file has its own
      *> counter (GR7a), so the qualifier picks the file:
      *>   F1: OPEN, 2 WRITEs -> 3   "IN-F1=03"  "OF-F1=03"
      *>   F2: OPEN, 1 WRITE  -> 2   "IN-F2=02"  "OF-F2=02"
      *>   G (G2LCT04B): OPEN, WRITE AFTER 2 -> 3   "BARE=03"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2LCT04A.TXT".
           SELECT F2 ASSIGN TO "G2LCT04B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2 LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "B" TO R1.
           WRITE R1.
           MOVE "C" TO R2.
           WRITE R2.
           MOVE LINAGE-COUNTER IN F1 TO N.
           DISPLAY "IN-F1=" N.
           MOVE LINAGE-COUNTER OF F1 TO N.
           DISPLAY "OF-F1=" N.
           MOVE LINAGE-COUNTER IN F2 TO N.
           DISPLAY "IN-F2=" N.
           MOVE LINAGE-COUNTER OF F2 TO N.
           DISPLAY "OF-F2=" N.
           CLOSE F1 F2.
           CALL "G2LCT04B".
           GOBACK.
       END PROGRAM G2LCT04.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT04B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "G2LCT04C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  G LINAGE IS 5 LINES.
       01  GR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT G.
           MOVE "D" TO GR.
           WRITE GR AFTER ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER TO N.
           DISPLAY "BARE=" N.
           CLOSE G.
           EXIT PROGRAM.
       END PROGRAM G2LCT04B.
      *>--- test
      *> id: g2lct01_linage_counter_in_procedure_statements
      *> rules: [2002-SR-8.4.2.13.2-1, 2002-SR-8.4.2.13.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.2 SR1 - "LINAGE-COUNTER may be referenced only in
      *> procedure division statements." The granted form: LINAGE-COUNTER
      *> referenced in procedure division statements - MOVE, IF, COMPUTE
      *> and, at 2002, the communication SEND ... AFTER ADVANCING
      *> identifier-3 LINES (§2002:A.2.6.2 SR4: "Identifier-3 shall
      *> reference an integer data item"; LINAGE-COUNTER is an "unsigned
      *> integer data item", §2002:8.4.2.13.3 GR1).
      *> §2002:8.4.2.13.2 SR2 - LINAGE-COUNTER "shall not be referenced as
      *> a receiving operand": every reference here is a SENDING operand
      *> (qualified and not), which SR2 leaves legal; the refusals of
      *> the receiving uses are g2lct02 and g2lct03.
      *> Values (§2002:13.16.32.3 GR7): OPEN OUTPUT sets it to one (GR7d);
      *> a WRITE without ADVANCING increments it by one (GR7c3); a WRITE
      *> AFTER ADVANCING 3 LINES by three (GR7c2).
      *>   OPEN    -> 1: "LC1 01"
      *>   WRITE   -> 2: "LC2 OK" (IF LINAGE-COUNTER = 2)
      *>   COMPUTE N = LINAGE-COUNTER OF LPF * 10 -> "LC3 20"
      *>   WRITE AFTER ADVANCING 3 -> 5: "LC4 05"
      *>   SEND ... AFTER ADVANCING LINAGE-COUNTER LINES accepted: "SENT"
      *> (the message's disposition belongs to the MCS and is not shown).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N   PIC 99.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE LINAGE-COUNTER TO N.
           DISPLAY "LC1 " N.
           MOVE "L1" TO LREC.
           WRITE LREC.
           IF LINAGE-COUNTER = 2
               DISPLAY "LC2 OK"
           ELSE
               DISPLAY "LC2 NOT-2"
           END-IF.
           COMPUTE N = LINAGE-COUNTER OF LPF * 10.
           DISPLAY "LC3 " N.
           MOVE "L2" TO LREC.
           WRITE LREC AFTER ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER OF LPF TO N.
           DISPLAY "LC4 " N.
           SEND OUT-CD FROM MSG WITH EMI
               AFTER ADVANCING LINAGE-COUNTER LINES.
           DISPLAY "SENT".
           CLOSE LPF.
           GOBACK.
       END PROGRAM G2LCT01.
      *>--- test
      *> id: g2lct02-linage-counter-move-receiving
      *> rules: [2002-SR-8.4.2.13.2-2]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.2 SR2 - "The LINAGE-COUNTER identifier shall not
      *> be referenced as a receiving operand." Here it is
      *> a MOVE receiving operand, unqualified
      *> (the format admits IN/OF file-name-1, §2002:8.4.2.13.1).
      *> §2002:13.16.32.3 GR7b agrees: "only the input-output control
      *> system may change the value of LINAGE-COUNTER". Everything else
      *> is legal (the same references as sending operands are accepted
      *> in g2lct01), so the refusal is expected on the MOVE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE 1 TO LINAGE-COUNTER.
           CLOSE LPF.
           STOP RUN.
      *>--- test
      *> id: g2lct03-linage-counter-add-receiving-qualified
      *> rules: [2002-SR-8.4.2.13.2-2]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.2 SR2 - "The LINAGE-COUNTER identifier shall not
      *> be referenced as a receiving operand." Here it is
      *> the ADD receiving operand, qualified by file-name
      *> (the format admits IN/OF file-name-1, §2002:8.4.2.13.1).
      *> §2002:13.16.32.3 GR7b agrees: "only the input-output control
      *> system may change the value of LINAGE-COUNTER". Everything else
      *> is legal (the same references as sending operands are accepted
      *> in g2lct01), so the refusal is expected on the ADD line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           ADD 1 TO LINAGE-COUNTER OF LPF.
           CLOSE LPF.
           STOP RUN.
      *>--- test
      *> id: g2lct05-linage-counter-unqualified-two-files
      *> rules: [2002-SR-8.4.2.13.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.13.2 SR3 defers to §2002:8.4.1.1.2 SR6:
      *> "LINAGE-COUNTER shall be qualified if more than one file
      *> description entry containing a LINAGE clause has been specified
      *> in the source element." F1 and F2 both carry LINAGE in this
      *> source element, so the bare LINAGE-COUNTER is refused on the
      *> MOVE line; the same reference qualified is accepted in g2lct04.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2LCT05A.TXT".
           SELECT F2 ASSIGN TO "G2LCT05B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 20 LINES.
       01  R1 PIC X(20).
       FD  F2 LINAGE IS 30 LINES.
       01  R2 PIC X(20).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE LINAGE-COUNTER TO N.
           DISPLAY "N=" N.
           CLOSE F1 F2.
           STOP RUN.
