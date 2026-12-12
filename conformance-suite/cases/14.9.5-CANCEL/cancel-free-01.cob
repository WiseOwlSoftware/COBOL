*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb154_cancel_scope
*> rules: [GR-14.9.5.4-2, GR-14.9.5.4-7, GR-14.9.5.4-10, GR-14.9.5.4-12]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FCTR154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) VALUE 0.
       LINKAGE SECTION.
       01 RES PIC 9(4).
       PROCEDURE DIVISION RETURNING RES.
       MAIN.
           ADD 1 TO C
           MOVE C TO RES
           GOBACK.
       END FUNCTION FCTR154.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB154SC.
      *> kb/Work PB154 - 8.4.6.3 first paragraph: a program-name is
      *> referenced only by CALL/CANCEL/program-address/end-marker, and a
      *> FUNCTION-ID's name is a FUNCTION-name - so CANCEL "FCTR154" is
      *> the GR7 no-op and the UDF's static counter SURVIVES (it answered
      *> 1 again before, its statics wrongly re-initialized). GR12: a
      *> zero-length DYNAMIC LENGTH target is no effect. GR7: a name that
      *> does not locate a program is no effect. (The GR4 containee
      *> cascade and GR7's never-called/already-canceled arms are
      *> pb154_cancel_cascade's subject, plus NIST IC203A.)
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FCTR154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       01 DL PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FCTR154
           DISPLAY "F1=" R
           COMPUTE R = FUNCTION FCTR154
           DISPLAY "F2=" R
           CANCEL "FCTR154"
           COMPUTE R = FUNCTION FCTR154
           DISPLAY "F3=" R
           CALL "HLP154"
           CANCEL DL
           CALL "HLP154"
           CANCEL "NOPE154"
           CALL "HLP154"
           GOBACK.
       END PROGRAM PB154SC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HLP154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO N
           DISPLAY "H=" N
           GOBACK.
       END PROGRAM HLP154.
*>--- test
*> id: pb234_recursive_address_of_static
*> rules: [GR-14.9.5.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB234 - ADDRESS OF a static WORKING-STORAGE item of a
      *> RECURSIVE program. Before PB234 the program was refused outright
      *> (COBOL0899); nothing in 8.4.3.11 or 14.9.5.4 forbids it.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES:
      *>  - 13.5.4 GR1: the working-storage of a program without the initial
      *>    attribute is STATIC data - one copy shared by every activation.
      *>    The first CALL writes "WXYZ" through a BASED view of ADDRESS OF W
      *>    (8.4.3.11.4 GR1 / 14.9.39.4 GR13), so the direct DISPLAY sees
      *>    W=WXYZ, and the nested (recursive) activation's own ADDRESS OF W
      *>    names the SAME copy: INNER=WXYZ, and the two data-pointers are
      *>    equal (8.8.4.2): SAME.
      *>  - The second CALL without CANCEL finds the last-used state
      *>    (14.6.2.3.3): ENTRY=WXYZ D=2.
      *>  - 14.9.5.4 GR3: after CANCEL the next CALL finds the INITIAL state -
      *>    14.6.2.3.2 action 2 re-seeds W from its VALUE: ENTRY=ABCD D=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB234MN.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB234RC"
           CALL "PB234RC"
           CANCEL "PB234RC"
           CALL "PB234RC"
           GOBACK.
       END PROGRAM PB234MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB234RC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 D PIC 9 VALUE 0.
       01 R PIC 9 VALUE 0.
       01 P USAGE POINTER.
       01 B PIC X(4) BASED.
       LOCAL-STORAGE SECTION.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           IF R = 1
               MOVE 0 TO R
               SET Q TO ADDRESS OF W
               SET ADDRESS OF B TO Q
               DISPLAY "INNER=" B
               IF Q = P
                   DISPLAY "SAME"
               ELSE
                   DISPLAY "DIFFERENT"
               END-IF
               GOBACK
           END-IF
           ADD 1 TO D
           DISPLAY "ENTRY=" W " D=" D
           SET P TO ADDRESS OF W
           SET ADDRESS OF B TO P
           MOVE "WXYZ" TO B
           DISPLAY "W=" W
           MOVE 1 TO R
           CALL "PB234RC"
           GOBACK.
       END PROGRAM PB234RC.
*>--- test
*> id: pb5847_cancel_implicit_close_status
*> rules: [GR-14.9.5.4-9, GR-14.9.5.4-4, GR-14.9.6.4-4]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB5847. During a CANCEL "an implicit CLOSE statement without
*> any optional phrases is executed for each file-name associated with an
*> internal file connector that is open" (14.9.5.4 GR9), and a CLOSE
*> "causes the value of the I-O status associated with file-name-1 to be
*> updated" (14.9.6.4 GR4), so GST, a GLOBAL item of this container that
*> outlives the cancelled program, reads 00 after the CANCEL where the last
*> READ left 10 (B 00; 10 before the fix). The reCALL's OPEN gives 00, not
*> 41 (the second C 00). A closed file gets no implicit CLOSE: the 42 of a
*> second explicit CLOSE stands (E 42). GR4 cancels the contained programs
*> first: a RECURSIVE containee of a RECURSIVE container has no live
*> instance once both returned, and its close still stores into the outer
*> GLOBAL item (G 00; it ended the run unit with an exception before).
IDENTIFICATION DIVISION.
PROGRAM-ID. W5847P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GST PIC XX GLOBAL.
PROCEDURE DIVISION.
    CALL "W5847Q"
    DISPLAY "A " GST
    CANCEL "W5847Q"
    DISPLAY "B " GST
    CALL "W5847Q"
    CANCEL "W5847Q"
    CALL "W5847U"
    DISPLAY "D " GST
    CANCEL "W5847U"
    DISPLAY "E " GST
    CALL "W5847R"
    DISPLAY "F " GST
    CANCEL "W5847R"
    DISPLAY "G " GST
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. W5847Q.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT QF ASSIGN TO "W5847Q.DAT" FILE STATUS IS GST.
DATA DIVISION.
FILE SECTION.
FD QF.
01 QR PIC X(4).
PROCEDURE DIVISION.
    OPEN OUTPUT QF
    DISPLAY "C " GST
    MOVE "QQQQ" TO QR
    WRITE QR
    CLOSE QF
    OPEN INPUT QF
    READ QF AT END DISPLAY "UNEXPECTED EOF" END-READ
    READ QF AT END CONTINUE END-READ
    GOBACK.
END PROGRAM W5847Q.

IDENTIFICATION DIVISION.
PROGRAM-ID. W5847U.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT UF ASSIGN TO "W5847U.DAT" FILE STATUS IS GST.
DATA DIVISION.
FILE SECTION.
FD UF.
01 UR PIC X(4).
PROCEDURE DIVISION.
    OPEN OUTPUT UF
    CLOSE UF
    CLOSE UF
    GOBACK.
END PROGRAM W5847U.

IDENTIFICATION DIVISION.
PROGRAM-ID. W5847R RECURSIVE.
PROCEDURE DIVISION.
    CALL "W5847V"
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. W5847V RECURSIVE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT VF ASSIGN TO "W5847V.DAT" FILE STATUS IS GST.
DATA DIVISION.
FILE SECTION.
FD VF.
01 VR PIC X(4).
PROCEDURE DIVISION.
    OPEN OUTPUT VF
    MOVE "VVVV" TO VR
    WRITE VR
    CLOSE VF
    OPEN INPUT VF
    READ VF AT END DISPLAY "UNEXPECTED EOF" END-READ
    READ VF AT END CONTINUE END-READ
    GOBACK.
END PROGRAM W5847V.
END PROGRAM W5847R.
END PROGRAM W5847P.
*>--- test
*> id: pb3355-cancel-target-strong-group
*> rules: [SR-14.9.5.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.5.3 SR1: "Identifier-1 shall be defined as an alphanumeric or national data item"
      *> (cite.py --check 14.9.5.3 "Identifier-1 shall be defined as an alphanumeric or national data item" -> OK).
      *> The rule names a CATEGORY (8.5.2.1: "Use of the name of a data class or data category in the rules of COBOL
      *> refers to the category unless class is specifically indicated" -> OK) and "Both the class and the category
      *> of a strongly-typed group item are the type-name specified in the TYPE clause" (8.5.2.1 -> OK), so the
      *> strongly-typed group V is not an alphanumeric data item and CANCEL V is refused (COBOL1696).
      *> Why this can fail: the class lattice answers alphanumeric for a strongly-typed group (15.3 item 2, a function
      *> ARGUMENT), so a screen that asked it accepted the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CAN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 F1 PIC X(8).
       01 V TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB3355SB" TO F1 OF V
           CANCEL V
           STOP RUN.
*>--- test
*> id: pb237-cancel-prototype-undeclared
*> rules: [SR-14.9.5.3-3]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.5.3 syntax rule 3: "Program-prototype-name-1 shall be a
      *> program prototype specified in the REPOSITORY paragraph." 14.9.5.2's operand
      *> brace is {identifier-1 | literal-1 | program-prototype-name-1}; MY-PROTO is a
      *> bare word, so it can only be identifier-1 or program-prototype-name-1, and it
      *> is neither - no data item of that name is defined and no program-specifier
      *> declares it (12.3.8.2), nor is it a containing program's name (8.4.6.8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NCAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM OTHER-PROTO.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL MY-PROTO.
           STOP RUN.
