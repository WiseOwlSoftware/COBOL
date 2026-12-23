*>--- conformance-case
*> id: pb8110_returning_slice_run_time_check
*> rules: [2002-GR-14.8.22.3-7, 2002-GR-14.8.4.3-3, 2014-GR-14.9.22.3-7, GR-14.9.23.4-7, GR-14.9.4.4-3,
*>    2014-GR-14.8-p2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8110 - where the activated element is known only when the statement runs, a reference-modified
      *> RETURNING item is compared at its evaluated length. 8.4.3.3.4 GR5 c): "The evaluation of length specifies the
      *> number of bit positions or character positions of the data item to be used in the operation" (cite.py --check
      *> "§2023:8.4.3.3.4 GR5c" -> OK). 14.8.3.2: "the receiving operand shall be of the same length as the sending
      *> operand" (OK §2023:14.8.3.2). 14.9.23.4 GR7 c), a universal reference: a violation sets EC-OO-UNIVERSAL to exist
      *> and the method is not run; 14.9.4.4 GR3 d), a CALL: it sets EC-PROGRAM-ARG-MISMATCH to exist.
      *> A leg fails if the slice is measured as the whole item (8) or as the most it could have (Y8(1:N): 8), which
      *> refuses the legs with 4 and cannot tell them from the legs with 2, or if the shorter slice takes a cut result.
      *> DERIVATION (Y8 = "ABCDEFGH" before each leg; both activated elements return a 4-character group):
      *>   U1  Y8(1:N), N = 4, universal    4 = 4 -> grp4EFGH
      *>   U2  Y8(1:N), N = 2, universal    2 # 4 -> HANDLED=EC-OO-UNIVERSAL, ABCDEFGH
      *>   U3  Y8 whole, universal          8 # 4 -> HANDLED=EC-OO-UNIVERSAL, ABCDEFGH
      *>   C1  Y8(1:N), N = 4, CALL PN      4 = 4 -> prg4EFGH
      *>   C2  Y8(1:N), N = 2, CALL PN      2 # 4 -> the ON EXCEPTION phrase, ABCDEFGH
      *>   C3  Y8(3:4), CALL PN             4 = 4 -> ABprg4GH
       >>TURN EC-OO CHECKING ON
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8110B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C8110B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 Y8 PIC X(8).
       01 N PIC 9 VALUE 4.
       01 PN PIC X(6) VALUE "Q8110B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE C8110B "NEW" RETURNING U
           MOVE "ABCDEFGH" TO Y8
           INVOKE U "GG" RETURNING Y8(1:N)
           DISPLAY "U1 " Y8
           MOVE "ABCDEFGH" TO Y8
           MOVE 2 TO N
           INVOKE U "GG" RETURNING Y8(1:N)
           DISPLAY "U2 " Y8
           INVOKE U "GG" RETURNING Y8
           DISPLAY "U3 " Y8
           MOVE 4 TO N
           CALL PN RETURNING Y8(1:N)
             ON EXCEPTION DISPLAY "C1 EXCEPTION"
           END-CALL
           DISPLAY "C1 " Y8
           MOVE "ABCDEFGH" TO Y8
           MOVE 2 TO N
           CALL PN RETURNING Y8(1:N)
             ON EXCEPTION DISPLAY "C2 " FUNCTION EXCEPTION-STATUS
           END-CALL
           DISPLAY "C2 " Y8
           CALL PN RETURNING Y8(3:4)
             ON EXCEPTION DISPLAY "C3 EXCEPTION"
           END-CALL
           DISPLAY "C3 " Y8
           STOP RUN.
       END PROGRAM P8110B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q8110B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "prg4" TO L
           GOBACK.
       END PROGRAM Q8110B.

       IDENTIFICATION DIVISION.
       CLASS-ID. C8110B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "grp4" TO L.
       END METHOD GG.
       END OBJECT.
       END CLASS C8110B.
