      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: set-pointer-by-standard-below-2002
      *> rules: [2002-GR-14.8.35.3-16]
      *>---
      *> The OPTIONS paragraph (ARITHMETIC IS STANDARD) and the >>TURN
      *> directive are COBOL-2002 introductions, so COBOL-85 refuses
      *> the program that the 2002 golden
      *> set-pointer-by-standard-sdidi-amount accepts (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTRSB.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF PIC X VALUE "A".
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-RANGE-PTR CHECKING ON
           SET P TO ADDRESS OF BUF.
           SET P UP BY 1.
           STOP RUN.
      *>--- test
      *> id: set-pointer-by-standard-sdidi-amount
      *> rules: [2002-GR-14.8.35.3-16, 2002-GR-14.8.35.3-17]
      *> accept: [2002]
      *>---
      *> SET pointer UP BY arithmetic-expression-3 under ARITHMETIC IS
      *> STANDARD (kb/Work PB5619). The amount is a standard
      *> intermediate value, tested as it is, not landed at a fixed
      *> scale first.
      *> §2002:14.8.35.3 GR16: "If arithmetic-expression-3 does not
      *> evaluate to an integer, the EC-SIZE-ADDRESS exception
      *> condition is set to exist, the execution of the SET statement
      *> is unsuccessful, and the content of identifier-9 is
      *> unchanged."
      *> T1 amount = 1 + 1/10**20 = 1.00000000000000000001, 21 digits,
      *>    inside the 32-digit standard intermediate (§2002:8.8.1.3.5
      *>    division: exact quotient truncated to 32 significant
      *>    digits). Not an integer: EC-SIZE-ADDRESS, P stays at B1.
      *>    A scale-6 landing read it as 1 and moved P.
      *> §2002:14.8.35.3 GR17: the EC-RANGE-PTR exception condition is
      *> set to exist when the resulting address is not representable,
      *> and the content of identifier-9 is unchanged.
      *> T2 amount = 10 ** 40, an integer no address can take: the
      *>    condition is EC-RANGE-PTR (handled, P stays at B1), not a
      *>    size error that ends the run unit.
      *> T3 control: amount = 1 + 2 / 2 = 2, an integer. P moves to B3.
      *> ARITHMETIC IS STANDARD is a 2002-2014 clause (2023 removed it,
      *> COBOL0807); the rules are 2002-band, so the golden is accepted at 2002.
      *> Each leg fails if the SET moves P, raises another condition,
      *> or ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTRSD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF.
          05 B1 PIC X VALUE "A".
          05 B2 PIC X VALUE "B".
          05 B3 PIC X VALUE "C".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       H1-P.
           DISPLAY "HANDLED=EC-SIZE-ADDRESS".
           RESUME AT NEXT STATEMENT.
       H2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PTR.
       H2-P.
           DISPLAY "HANDLED=EC-RANGE-PTR".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-SIZE-ADDRESS EC-RANGE-PTR CHECKING ON
           SET Q TO ADDRESS OF B1.
           SET P TO ADDRESS OF B1.
           SET P UP BY ONE + ONE / 100000000000000000000.
           IF P = Q DISPLAY "T1 UNMOVED" ELSE DISPLAY "T1 MOVED" END-IF.
           SET P UP BY 10 ** 40.
           IF P = Q DISPLAY "T2 UNMOVED" ELSE DISPLAY "T2 MOVED" END-IF.
           SET Q TO ADDRESS OF B3.
           SET P UP BY ONE + 2 / 2.
           IF P = Q DISPLAY "T3 AT-B3" ELSE DISPLAY "T3 ELSEWHERE"
           END-IF.
           GOBACK.
       END PROGRAM SETPTRSD.
      *>--- test
      *> id: set-index-outside-table-below-2002
      *> rules: [2002-GR-14.8.35.3-2]
      *>---
      *> The >>TURN directive is a COBOL-2002 introduction, so
      *> COBOL-85 refuses the program that the 2002 golden
      *> set-index-outside-table-checked accepts (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIXTBLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC X OCCURS 10 INDEXED BY IX1.
       01 T2.
          05 E2 PIC X OCCURS 5 INDEXED BY IX2.
       01 N PIC 99.
       01 NX PIC XX.
       01 V PIC 99 VALUE 11.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P.
           DISPLAY "EC".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
           SET IX1 TO 3.
           SET N TO IX1. MOVE N TO NX. DISPLAY "A=" NX.
           SET IX1 TO V.
           SET N TO IX1. MOVE N TO NX. DISPLAY "B=" NX.
           SET IX1 TO 10.
           SET N TO IX1. MOVE N TO NX. DISPLAY "C=" NX.
           SET IX1 UP BY 1.
           SET N TO IX1. MOVE N TO NX. DISPLAY "D=" NX.
           SET IX1 DOWN BY 9.
           SET N TO IX1. MOVE N TO NX. DISPLAY "E=" NX.
           SET IX1 DOWN BY 1.
           SET N TO IX1. MOVE N TO NX. DISPLAY "F=" NX.
           SET IX1 TO 0.
           SET N TO IX1. MOVE N TO NX. DISPLAY "G=" NX.
           SET IX1 IX2 TO 4.
           SET N TO IX1. MOVE N TO NX. DISPLAY "H=" NX.
           SET N TO IX2. MOVE N TO NX. DISPLAY "I=" NX.
           SET IX1 TO 8.
           SET IX2 TO IX1.
           SET N TO IX2. MOVE N TO NX. DISPLAY "J=" NX.
           STOP RUN.
      *>--- test
      *> id: set-index-outside-table-checked
      *> rules: [2002-GR-14.8.35.3-2, 2002-GR-14.8.35.3-3]
      *> accept: [2002]
      *>---
      *> SET index-name TO a value outside its table, and UP BY / DOWN BY
      *> past either end, with EC-BOUND-SUBSCRIPT checking enabled
      *> (kb/Work PB5674).
      *> §2002:14.8.35.3 GR2a.1: "If arithmetic-expression-1 is
      *> specified, a subscript is determined by evaluating
      *> arithmetic-expression-1 as described in 8.4.1.2, Subscripts.
      *> If the evaluation of that subscript is successful, index-name-1
      *> is set to a value causing it to refer to the table element
      *> that corresponds in occurrence number to that subscript;
      *> otherwise the execution of the SET statement is unsuccessful
      *> and the content of the receiving operand is unchanged."
      *> §2002:8.4.1.2.3 GR2: a subscript "less than one or greater
      *> than the highest permissible occurrence number" sets the
      *> EC-BOUND-SUBSCRIPT exception condition to exist.
      *> §2002:14.8.35.3 GR3b: the index incremented (UP BY) or
      *> decremented (DOWN BY) is a valid subscript, "otherwise the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist, the
      *> execution of the SET statement is unsuccessful, and the
      *> content of the receiving operand is unchanged."
      *> T1 is a table of 10.  A: SET TO 3 is valid.  B: TO 11 raises,
      *> IX1 stays 3.  C: TO 10, the highest, is valid.  D: UP BY 1
      *> would give 11: raises, stays 10.  E: DOWN BY 9 gives 1, valid.
      *> F: DOWN BY 1 would give 0: raises, stays 1.  G: TO 0 raises,
      *> stays 1.  H and I: both receivers of SET IX1 IX2 TO 4 take
      *> it, T2 being a table of 5.  J: index-name-2 as the sender
      *> (GR2a.3) is placed unchanged and tests nothing, so IX2 takes 8
      *> although T2 has 5 occurrences.
      *> Each leg fails if the SET stores the value, runs no
      *> declarative, or tests the table for an index sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIXTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC X OCCURS 10 INDEXED BY IX1.
       01 T2.
          05 E2 PIC X OCCURS 5 INDEXED BY IX2.
       01 N PIC 99.
       01 NX PIC XX.
       01 V PIC 99 VALUE 11.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P.
           DISPLAY "EC".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
           SET IX1 TO 3.
           SET N TO IX1. MOVE N TO NX. DISPLAY "A=" NX.
           SET IX1 TO V.
           SET N TO IX1. MOVE N TO NX. DISPLAY "B=" NX.
           SET IX1 TO 10.
           SET N TO IX1. MOVE N TO NX. DISPLAY "C=" NX.
           SET IX1 UP BY 1.
           SET N TO IX1. MOVE N TO NX. DISPLAY "D=" NX.
           SET IX1 DOWN BY 9.
           SET N TO IX1. MOVE N TO NX. DISPLAY "E=" NX.
           SET IX1 DOWN BY 1.
           SET N TO IX1. MOVE N TO NX. DISPLAY "F=" NX.
           SET IX1 TO 0.
           SET N TO IX1. MOVE N TO NX. DISPLAY "G=" NX.
           SET IX1 IX2 TO 4.
           SET N TO IX1. MOVE N TO NX. DISPLAY "H=" NX.
           SET N TO IX2. MOVE N TO NX. DISPLAY "I=" NX.
           SET IX1 TO 8.
           SET IX2 TO IX1.
           SET N TO IX2. MOVE N TO NX. DISPLAY "J=" NX.
           GOBACK.
       END PROGRAM SETIXTBL.
      *>--- test
      *> id: g2-set-last-exception-off
      *> rules: [2002-GR-14.8.35.3-25]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR25 (Format 12, SET LAST EXCEPTION TO OFF) -
      *> "The predefined object reference EXCEPTION-OBJECT is set to
      *> null, and the last exception status is set to indicate no
      *> exception." Each half is shown going from set to cleared.
      *> Status half: EC-OVERFLOW-STRING is enabled, STRING overflows
      *> (§2002:14.8.39.3 GR8b), non-fatal with no applicable
      *> declarative, so execution continues and the last exception
      *> status names it; FUNCTION EXCEPTION-STATUS returns the 31-char
      *> left-justified name, and spaces when the status indicates no
      *> exception (§2002:15.28.2 RV1).
      *>   S1=[EC-OVERFLOW-STRING + 13 spaces]  then OFF:  S2=[31 sp]
      *> Object half: RAISE O runs the USE AFTER EXCEPTION OBJECT CX
      *> declarative (DECL), sets EXCEPTION-OBJECT to O and the status
      *> to "an exception object has been raised" (§2002:14.5.12.1.4),
      *> and execution continues after the RAISE:
      *>   O3=NONNULL S3=[EXCEPTION-OBJECT + 15 spaces]
      *> then OFF:  O4=NULL S4=[31 spaces]
      *> Fails if OFF leaves either EXCEPTION-OBJECT or the status set.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CX.
       01 R USAGE OBJECT REFERENCE.
       01 W PIC X(2).
       01 Z PIC X(7).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION OBJECT CX.
       H-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           STRING "ABCDEF" DELIMITED BY SIZE INTO W.
           DISPLAY "S1=[" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           DISPLAY "S2=[" FUNCTION EXCEPTION-STATUS "]".
           INVOKE CX "NEW" RETURNING O.
           RAISE O.
           SET R TO EXCEPTION-OBJECT.
           IF R = NULL MOVE "NULL" TO Z ELSE MOVE "NONNULL" TO Z
           END-IF.
           DISPLAY "O3=" Z(1:7) " S3=[" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           SET R TO EXCEPTION-OBJECT.
           IF R = NULL MOVE "NULL" TO Z ELSE MOVE "NONNULL" TO Z
           END-IF.
           DISPLAY "O4=" Z " S4=[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
       END PROGRAM G2SET02.
       IDENTIFICATION DIVISION.
       CLASS-ID. CX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CX.
      *>--- test
      *> id: set-index-by-standard-sdidi-amount
      *> rules: [2002-GR-14.8.35.3-3]
      *> accept: [2002]
      *>---
      *> SET index-name UP BY arithmetic-expression-2 under ARITHMETIC IS
      *> STANDARD (kb/Work PB5619), the index sibling of
      *> set-pointer-by-standard-sdidi-amount: the amount is a standard
      *> intermediate value, tested as it is.
      *> §2002:14.8.35.3 GR3a: "If arithmetic-expression-2 does not
      *> evaluate to an integer, the EC-BOUND-SUBSCRIPT exception
      *> condition is set to exist, the execution of the SET statement
      *> is unsuccessful, and the content of the receiving operand is
      *> unchanged."
      *> T1 amount = 1 + 1/10**20 (21 digits, within the 32-digit
      *>    standard intermediate, §2002:8.8.1.3.5). Not an integer:
      *>    EC-BOUND-SUBSCRIPT is handled and IX still refers to
      *>    element 1, "A". A scale-6 landing read the amount as 1.
      *> T2 control: amount = 1 + 2 / 2 = 2. IX refers to element 3, "C".
      *> Each leg fails if IX moves in T1, another condition is raised,
      *> or the run unit ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIXSD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1-P.
           DISPLAY "HANDLED=EC-BOUND-SUBSCRIPT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
           MOVE "ABCDE" TO TBL.
           SET IX TO 1.
           SET IX UP BY ONE + ONE / 100000000000000000000.
           DISPLAY "T1 " E (IX).
           SET IX UP BY ONE + 2 / 2.
           DISPLAY "T2 " E (IX).
           GOBACK.
       END PROGRAM SETIXSD.
      *>--- test
      *> id: g2set03-set-receiver-index-or-integer
      *> rules: [2002-SR-14.8.35.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR1 (format 1) - "Identifier-1 shall
      *>   reference a data item of class index or an integer data
      *>   item." Each receiver below is one of the two, so each SET
      *>   is accepted:
      *> INT - five integer receivers in one SET: display, binary,
      *>   packed-decimal, PIC 9(3) USAGE NATIONAL (category and class
      *>   numeric in 2002, §2002:8.5.2.9 GR1, kb/Work PB5625
      *>   reading B) and the MESSAGE COUNT item of a 2002 input CD
      *>   (an unsigned integer). §2002:14.8.35.3 GR2c sets each "to
      *>   the occurrence number of the table element referenced by
      *>   index-name-2": IX is at element 3, so every one is 003.
      *> IDX - W-IXD USAGE INDEX (class index) receives IX unchanged
      *>   (GR2b); W-IXD2 receives W-IXD unchanged (GR2b); IX set TO
      *>   W-IXD2 (GR2a.2) refers to element 3 again: TE (IX) = "C"
      *>   and SET W-D TO IX gives 003.
      *> The refusals g2set04 (PIC 9V9, not an integer) and g2set05
      *> (PIC X, neither) are the rule's prohibiting half.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       01  TB2.
           05  TE2 PIC X OCCURS 5 INDEXED BY IX2.
       01  W-D   PIC 9(3) VALUE 0.
       01  W-B   PIC 9(4) USAGE BINARY VALUE 0.
       01  W-P   PIC S9(3) USAGE PACKED-DECIMAL VALUE 0.
       01  W-NU  PIC 9(3) USAGE NATIONAL VALUE 0.
       01  W-IXD  USAGE INDEX.
       01  W-IXD2 USAGE INDEX.
       01  W-OUT PIC 9(3).
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "ABCDE" TO TB
           MOVE 0 TO IN-COUNT
           SET IX TO 3
           SET W-D W-B W-P W-NU IN-COUNT TO IX
           DISPLAY "INT-D=" W-D
           MOVE W-B TO W-OUT
           DISPLAY "INT-B=" W-OUT
           MOVE W-P TO W-OUT
           DISPLAY "INT-P=" W-OUT
           MOVE W-NU TO W-OUT
           DISPLAY "INT-N=" W-OUT
           MOVE IN-COUNT TO W-OUT
           DISPLAY "INT-CD=" W-OUT
           SET W-IXD TO IX
           SET W-IXD2 TO W-IXD
           SET IX TO 1
           SET IX TO W-IXD2
           DISPLAY "IDX-E=" TE (IX)
           MOVE 0 TO W-D
           SET W-D TO IX
           DISPLAY "IDX-D=" W-D
           GOBACK.
       END PROGRAM G2SET03.
      *>--- test
      *> id: g2set04-set-receiver-noninteger
      *> rules: [2002-SR-14.8.35.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR1 (format 1) - "Identifier-1 shall
      *>   reference a data item of class index or an integer data
      *>   item."
      *> W-FR PIC 9V9 is numeric but not an integer data item, and
      *> not of class index, so the SET must be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       01  TB2.
           05  TE2 PIC X OCCURS 5 INDEXED BY IX2.
       01  W-FR  PIC 9V9 VALUE 0.
       PROCEDURE DIVISION.
       P-MAIN.
           SET IX TO 3
           SET W-FR TO IX
           STOP RUN.
      *>--- test
      *> id: g2set05-set-receiver-alphanumeric
      *> rules: [2002-SR-14.8.35.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR1 (format 1) - "Identifier-1 shall
      *>   reference a data item of class index or an integer data
      *>   item."
      *> W-FR PIC X(3) is class alphanumeric: neither an integer
      *> data item nor class index, so the SET must be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       01  TB2.
           05  TE2 PIC X OCCURS 5 INDEXED BY IX2.
       01  W-FR  PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       P-MAIN.
           SET IX TO 3
           SET W-FR TO IX
           STOP RUN.
      *>--- test
      *> id: pb5978-set-integer-item-cites-sr4-2002
      *> rules: [2002-SR-14.8.35.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 2002. §2002:14.8.35.2 SR4: "If
      *> identifier-1 references a numeric data item, index-name-2
      *> shall be specified." K is a numeric data item and SET K TO 3
      *> sends an integer, so the program is refused (COBOL2326), and
      *> the message cites the 2002 rule, not the 2023 one
      *> (§2023:14.9.39.3 SR4) it cited before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET K TO 3
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2-set-false-cd-condition-name
      *> rules: [2002-SR-14.8.35.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR7 - "If the FALSE phrase is specified, the
      *> FALSE phrase shall be specified in the VALUE clause of the
      *> data description entry for condition-name-1." The
      *> condition-names are level-88 entries in a record under an
      *> output CD (§2002:A.1.2.2 SR9), a reach the 2023 text has no
      *> CD for. The CD facility is obsolete (COBOL0903 warning).
      *> §2002:14.8.35.3 GR5: TRUE places the (first) VALUE literal;
      *> GR6: FALSE places "the literal in the FALSE phrase".
      *>   SET C-ON TO TRUE   -> A=Y ; SET C-ON TO FALSE -> B=N
      *>   SET N-OK TO TRUE   -> C=1 (first of 1 2)
      *>   SET N-OK TO FALSE  -> D=0
      *>   IF C-ON after FALSE -> E=OFF
      *> Fails if a CD condition-name with WHEN SET TO FALSE is
      *> refused, or if FALSE moves anything but its own literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CFLAG PIC X.
             88 C-ON VALUE "Y" WHEN SET TO FALSE "N".
          05 CNUM PIC 9.
             88 N-OK VALUE 1 2 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "?" TO CFLAG
           MOVE 7 TO CNUM
           SET C-ON TO TRUE
           DISPLAY "A=" CFLAG
           SET C-ON TO FALSE
           DISPLAY "B=" CFLAG
           SET N-OK TO TRUE
           DISPLAY "C=" CNUM
           SET N-OK TO FALSE
           DISPLAY "D=" CNUM
           IF C-ON DISPLAY "E=ON" ELSE DISPLAY "E=OFF" END-IF
           GOBACK.
       END PROGRAM G2SET01.
      *>--- test
      *> id: g2-set-false-cd-no-false-phrase
      *> rules: [2002-SR-14.8.35.2-7]
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR7 - "If the FALSE phrase is specified, the
      *> FALSE phrase shall be specified in the VALUE clause of the
      *> data description entry for condition-name-1."
      *> Leg: C-ON (a level-88 in a record under an output CD) has no
      *> WHEN SET TO FALSE phrase; SET C-ON TO FALSE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SETN1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CFLAG PIC X.
             88 C-ON VALUE "Y".
       PROCEDURE DIVISION.
       MAIN.
           SET C-ON TO FALSE
           STOP RUN.
