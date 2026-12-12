      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-value-sr18-sr19-cd-legal
      *> rules: [2002-SR-13.16.61.2-18, 2002-SR-13.16.61.2-19]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR18a - "when literal-2 is of a class other
      *> than alphanumeric or national, the value of literal-2 shall be
      *> less than the value of literal-3"; SR19 - "The value of
      *> literal-4 shall not be equal to the value of any occurrence of
      *> literal-2" nor (SR19a) "to any value in the range of any
      *> occurrence of literal-2 through literal-3, inclusive".
      *> The accepted leg, in a record under a CD entry (§2002:A.1.1.2):
      *> C-LOW VALUE 1 THRU 3 ascends (1 < 3) and its FALSE value 7 is
      *> outside 1..3; C-ONE VALUE 4 6 has FALSE value 5, equal to
      *> neither 4 nor 6.  Expected (each line derived):
      *>   SET C-LOW TO TRUE: §2002:14.8.35.3 GR5 "the conditional
      *>   variable is set to the value of the first literal that
      *>   appears in the VALUE clause" -> C=1
      *>   SET C-LOW TO FALSE: §2002:13.16.61.3 GR17 "the value of
      *>   literal-4 from the FALSE phrase is placed in the associated
      *>   conditional-variable" -> C=7
      *>   MOVE 3: §2002:8.8.4.1.4.2 GR1 the variable "falls in this
      *>   range, including the end values" -> 3 LOW, 7 NOT LOW
      *>   SET C-ONE TO FALSE -> D=5, then D=5 is NOT ONE; MOVE 6 -> ONE
      *> Fails if a legal ascending range or a legal FALSE value in the
      *> communication section is refused, or if SET / the condition
      *> test uses the wrong value.  The refusal legs are
      *> g2-value-sr18-thru-cd, g2-value-sr18-thru-nat,
      *> g2-value-sr19-false-in-range-cd, g2-value-sr19-false-equal-cd
      *> and g2-value-sr19-false-nat.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR19K.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 C PIC 9 VALUE 0.
              88 C-LOW VALUE 1 THRU 3 WHEN SET TO FALSE 7.
           05 D PIC 9 VALUE 0.
              88 C-ONE VALUES 4 6 WHEN SET TO FALSE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C-LOW TO TRUE
           DISPLAY "C=" C
           SET C-LOW TO FALSE
           DISPLAY "C=" C
           MOVE 3 TO C
           IF C-LOW DISPLAY "3 LOW" ELSE DISPLAY "3 NOT LOW"
               END-IF
           MOVE 7 TO C
           IF C-LOW DISPLAY "7 LOW" ELSE DISPLAY "7 NOT LOW"
               END-IF
           SET C-ONE TO FALSE
           DISPLAY "D=" D
           IF C-ONE DISPLAY "5 ONE" ELSE DISPLAY "5 NOT ONE"
               END-IF
           MOVE 6 TO D
           IF C-ONE DISPLAY "6 ONE" ELSE DISPLAY "6 NOT ONE"
               END-IF
           GOBACK.
       END PROGRAM G2VR19K.
      *>--- test
      *> id: g2-value-sr19-false-equal-cd
      *> rules: [2002-SR-13.16.61.2-19]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR19 - "The value of literal-4 shall not be
      *> equal to the value of any occurrence of literal-2."  In a
      *> record under a CD entry (§2002:A.1.1.2), C-EQ has VALUES 3 4
      *> and the FALSE value 4, equal to its second literal-2.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if a FALSE value equal to a later literal-2 is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR19B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 C PIC 9.
              88 C-EQ VALUES 3 4 WHEN SET TO FALSE 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VR19B.
      *>--- test
      *> id: g2-value-sr19-false-in-range-cd
      *> rules: [2002-SR-13.16.61.2-19]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR19a - "when literal-2 is of a class other
      *> than alphanumeric or national, the value of literal-4 shall
      *> not be equal to any value in the range of any occurrence of
      *> literal-2 through literal-3, inclusive."  In a record under a
      *> CD entry (§2002:A.1.1.2), C-MID has VALUE 1 THRU 3 and the
      *> FALSE value 2, inside 1..3.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if a FALSE value inside the range is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR19A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 C PIC 9.
              88 C-MID VALUE 1 THRU 3 WHEN SET TO FALSE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VR19A.
      *>--- test
      *> id: g2-value-sr19-false-nat
      *> rules: [2002-SR-13.16.61.2-19]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR19b - "when literal-2 is of class
      *> alphanumeric or national, and the runtime collating sequence
      *> is known, the value of literal-4 shall not be equal to the
      *> value of any literal-2 or any value in the range of any
      *> occurrence of literal-2 through literal-3, inclusive."  No
      *> locale or alphabet is named, so the native national sequence
      *> is known; the FALSE value N"B" lies in N"A" THRU N"C".
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if a national FALSE value inside the range is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR19N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC N.
           88 N-MID VALUE N"A" THRU N"C" WHEN SET TO FALSE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VR19N.
      *>--- test
      *> id: g2-value-sr22-f5-report
      *> rules: [2002-SR-13.16.61.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR22 - "Condition-name and content-validation
      *> formats shall not
      *> be specified in the report section." A format 5 (content-
      *> validation) entry
      *> (88 ... VALUES 1 THRU 5 ARE VALID) under a printable item of a
      *> detail group.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V22A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2v22a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DT TYPE DETAIL.
           05 LINE 1 COLUMN 1 PIC 9 SOURCE W.
              88 W-OK VALUES 1 THRU 5 ARE VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2-value-sr3-signed-cd
      *> rules: [2002-SR-13.16.61.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR3 - "If a signed numeric literal is
      *> specified, the subject of the entry shall be a signed numeric
      *> data item."  The accepted leg: a signed literal on a SIGNED
      *> item of a record under a CD entry (§2002:A.1.1.2: the CD area
      *> "may be implicitly redefined by user-specified record
      *> description entries"); §2002:13.16.61 "The VALUE clause
      *> specifies the initial value of communication section" items,
      *> and §2002:13.16.61.3 GR4 "VALUE clauses in the working-storage,
      *> local-storage, and communication sections take effect" when the
      *> program is placed in its initial state.
      *> CS is S99 SIGN LEADING SEPARATE: §2002:13.16.50.3 GR6b, the
      *> sign is '+' or '-' in its own leading position, so VALUE -7
      *> displays "-07" and VALUE +12 displays "+12".
      *> Fails if a signed literal on a signed CD item is refused, or
      *> if the CD record's initial values are not stored.
      *> The refusal leg is g2-value-sr3-unsigned-cd.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VS301.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CS PIC S99 SIGN IS LEADING SEPARATE VALUE -7.
           05 CP PIC S99 SIGN IS LEADING SEPARATE VALUE +12.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CS=" CS " CP=" CP.
           GOBACK.
       END PROGRAM G2VS301.
      *>--- test
      *> id: g2-value-sr3-unsigned-cd
      *> rules: [2002-SR-13.16.61.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR3 - "If a signed numeric literal is
      *> specified, the subject of the entry shall be a signed numeric
      *> data item."  CU is an UNSIGNED numeric item (PIC 99) of a
      *> record under a CD entry (§2002:A.1.1.2), and its VALUE is the
      *> signed literal +1.  +1 lies within the range PIC 99 indicates,
      *> so §2002:13.16.61.2 SR2 is met and only SR3 forbids the entry.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if the compiler accepts the signed literal on the
      *> unsigned communication-section item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VS302.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CU PIC 99 VALUE +1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VS302.
      *>--- test
      *> id: g2-value-sr9-table-format-condition
      *> rules: [2002-SR-13.16.61.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR9: "Formats 1 and 2 shall not be
      *> specified in a condition-name entry." A-ONE's VALUE clause
      *> is format 2 (table): literal FROM (subscript). A prohibiting
      *> syntax rule, so the program shall be refused (COBOL7987).
      *> Before kb/Work PB5713 the entry bound a condition with no
      *> value, and SET A-ONE (3) TO TRUE crashed the compiler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC 9 OCCURS 3.
              88 A-ONE VALUE 1 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           SET A-ONE (3) TO TRUE
           DISPLAY "NOT REFUSED".
           STOP RUN.
