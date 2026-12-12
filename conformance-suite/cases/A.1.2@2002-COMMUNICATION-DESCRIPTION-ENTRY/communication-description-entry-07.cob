      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 2002-GR-A_1_2_3-8
      *> rules: [2002-GR-A.1.2.3-8, 2002-GR-A.1.2.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR8 - RECEIVE provides in data-name-5 (MESSAGE
      *> DATE) "the date on which it recognized that the message was
      *> complete in the form 'YYMMDD'"; §2002:A.1.2.3 GR9 - and in
      *> data-name-6 (MESSAGE TIME) "the time at which it recognized
      *> that the message was complete in the form 'HHMMSSTT'". Each
      *> item "is not updated by the MCS other than as part of the
      *> execution of a RECEIVE statement."
      *> The two messages are defined to the MCS (mcs.json) with the
      *> date and time it recognized each complete, so the values are
      *> fixed inputs, never the clock. Legs: each RECEIVE sets both
      *> items from its message (fails if they stay zero or take the
      *> run's clock); ACCEPT MESSAGE COUNT, DISABLE INPUT and ENABLE
      *> INPUT leave the program's 111111/11111111 alone (fails if any
      *> other statement updates them). Column 2 is the status key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""enabled"":true"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE ",""messages"":[{""segments"":[""ONE""],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """date"":""021231"",""time"":""23595999""},{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """segments"":[""TWO""],""date"":""030101"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """time"":""00000001""}]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE ZERO TO IN-DATE IN-TIME.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "RECEIVE " IN-STAT " " IN-DATE " " IN-TIME.
           MOVE 111111 TO IN-DATE.
           MOVE 11111111 TO IN-TIME.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "ACCEPT  " IN-STAT " " IN-DATE " " IN-TIME.
           DISABLE INPUT CIN.
           DISPLAY "DISABLE " IN-STAT " " IN-DATE " " IN-TIME.
           ENABLE INPUT CIN.
           DISPLAY "ENABLE  " IN-STAT " " IN-DATE " " IN-TIME.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "RECEIVE " IN-STAT " " IN-DATE " " IN-TIME.
           GOBACK.
       END PROGRAM G2CD08.
      *>--- test
      *> id: 2002-SR-A_1_2_2-8
      *> rules: [2002-SR-A.1.2.2-8]
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR8 - "If none of the optional clauses of the
      *> CD entry is specified, a level 01 data description entry
      *> shall follow the CD entry." CD COUT (line 5 of the program)
      *> names none of the output clauses and the PROCEDURE DIVISION
      *> follows it, so no 01 entry follows. A compiler that accepts it
      *> fails. The satisfied branch (an 01 follows) is the accepted
      *> case 2002-SR-A_1_2_2-9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CDS8.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 2002-SR-A_1_2_2-9-value
      *> rules: [2002-SR-A.1.2.2-9]
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR9 - a refusal beside the accepted case
      *> 2002-SR-A_1_2_2-9: "only the first redefinition may contain
      *> VALUE clauses", so the VALUE clause of O2-ALL in OREC2, the
      *> second record under the output CD (line 10 of the program),
      *> is outside the rule. A compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CDS9V.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 OREC1.
          02 O1-DC PIC 9(4) VALUE 1.
          02 FILLER PIC X(19).
       01 OREC2.
          02 O2-ALL PIC X(23) VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 2002-SR-A_1_2_2-9
      *> rules: [2002-SR-A.1.2.2-9, 2002-SR-A.1.2.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR9 - "Record description entries subordinate
      *> to an output CD entry implicitly redefine the record area
      *> established by the output CD entry. Multiple redefinitions of
      *> this record are permitted; however, only the first
      *> redefinition may contain VALUE clauses."
      *> §2002:A.1.2.2 SR8 (the satisfied branch) - CD COUT names none
      *> of the optional clauses, so "a level 01 data description entry
      *> shall follow the CD entry": OREC1 does, and the case compiles.
      *> The area is 10 + 13 x 1 = 23 positions (§2002:A.1.2.3 GR16;
      *> SR11: no DESTINATION TABLE, one error key and one symbolic
      *> destination), laid out 9(4) 9(4) X(2) X(1) X(12); each record
      *> below is 23 positions.
      *> VALUE in the first redefinition takes effect when the program
      *> is placed in its initial state (§2002:13.16.61.3 GR4c.
      *> Legs (each fails if the records do not share one area, if a
      *> third redefinition is refused, or if OREC1's VALUEs are not
      *> applied):
      *>   R2 - OREC2 reads OREC1's VALUEs: 0001 0005 "00" "0" "DESTA"
      *>        + 7 spaces, so [00010005000DESTA       ].
      *>   R3 - OREC3's 9(8) is positions 1-8: 00010005.
      *>   M1 - MOVE ALL "Z" TO R2-ALL, then OREC1's status key and
      *>        symbolic destination read ZZ and ZZZZZZZZZZZZ.
      *>   M2 - MOVE 12345678 TO R3-NUM, then OREC1's destination count
      *>        and text length read 1234 and 5678.
      *> The communication facility is obsolete at 2002 (§2002:G):
      *> the COBOL0903 warning does not fail it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CDS9.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 OREC1.
          02 R1-DC PIC 9(4) VALUE 1.
          02 R1-TL PIC 9(4) VALUE 5.
          02 R1-SK PIC X(2) VALUE "00".
          02 R1-EK PIC X VALUE "0".
          02 R1-SD PIC X(12) VALUE "DESTA".
       01 OREC2.
          02 R2-ALL PIC X(23).
       01 OREC3.
          02 R3-NUM PIC 9(8).
          02 R3-REST PIC X(15).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "R2=[" R2-ALL "]".
           DISPLAY "R3=" R3-NUM.
           MOVE ALL "Z" TO R2-ALL.
           DISPLAY "M1=" R1-SK " " R1-SD.
           MOVE 12345678 TO R3-NUM.
           DISPLAY "M2=" R1-DC " " R1-TL.
           GOBACK.
       END PROGRAM G2CDS9.
