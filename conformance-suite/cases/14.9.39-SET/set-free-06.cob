*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb665-set-address-of-untyped-from-restricted
*> rules: [SR-14.9.39.3-19]
*> portable: unverified
*>---
      *> kb/Work PB665. ISO 14.9.39.3 SR19, last sentence: "If identifier-6 references a restricted data-pointer, either
      *> identifier-5 shall reference a data-pointer restricted to the same type or data-name-1 shall be a typed item of the
      *> type to which identifier-6 is restricted." SET ADDRESS OF names no identifier-5, so data-name-1 shall be that typed
      *> item: the untyped window W (from the pointer PS and from ADDRESS OF HOLDER, the other spelling of identifier-6)
      *> and R3, typed to a DIFFERENT, weakly-typed type, are each refused COBOL0869 ("third sentence"). The
      *> conforming spelling (R2, TYPE T-REC) and a plain pointer sender (PL) are legal and are the positive golden
      *> 2002/pb665_restricted_pointer_conforming.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB665N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-A PIC X(4).
          05 T-B PIC X(8).
       01 O-REC IS TYPEDEF.
          05 O-A PIC X(12).
       01 T-RP IS TYPEDEF USAGE POINTER TO T-REC.
       01 HOLDER TYPE T-REC.
       01 PS TYPE T-RP.
       01 PL USAGE POINTER.
       01 W PIC X(12) BASED.
       01 R3 TYPE O-REC BASED.
       01 R2 TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET PS TO ADDRESS OF HOLDER
           SET ADDRESS OF W TO PS
           SET ADDRESS OF R3 TO PS
           SET ADDRESS OF W TO ADDRESS OF HOLDER
           SET ADDRESS OF R2 TO PS
           SET ADDRESS OF W TO PL
           STOP RUN.
*>--- test
*> id: pb3682_set_restricted_pointer_to_typedef_group_clauses
*> rules: [SR-14.9.39.3-19, GR-13.18.52.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - A RESTRICTED DATA-POINTER'S TYPE IS ONE DESCRIPTION, WHICHEVER FORM THE COMPILER HOLDS.
      *>   14.9.39.3 SR19: "If identifier-5 references a restricted data-pointer, identifier-6 shall be the predefined address
      *>   NULL or shall reference a data-pointer restricted to the same type" (cite.py: OK  14.9.39.3 19)), and 8.4.3.11.4 GR2:
      *>   the address of a strongly-typed group item is "a restricted data-pointer that is restricted to the type of
      *>   identifier-1" (cite.py: OK  8.4.3.11.4 2)). So PA, restricted to TA, accepts the address of WA, whose type is TA -
      *>   whatever clause the declaration's group wrote for its members (13.18.60.4 GR1 hands a group's USAGE down to each
      *>   elementary item, cite.py: OK  13.18.60.4 1); the SIGN clause of a group applies the same way, 13.18.52.4 GR1).
      *>   The pointer's restriction names the type declaration itself (the TEMPLATE) and WA's type is the declaration its TYPE
      *>   clause copied, and the §2023:8.5.3.1 comparison reads both forms by the same characteristics. The usage walk and the SIGN
      *>   walk reached the copies and never the template, so the template's members kept the default usage and sign and the
      *>   same type was refused as two (COBOL0869).
      *>   Each leg can fail: any of the three SET statements is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF STRONG USAGE BINARY.
          05 A PIC 9(3).
       01 TB TYPEDEF STRONG SIGN IS LEADING SEPARATE.
          05 B PIC S9(3).
       01 TC TYPEDEF STRONG USAGE BINARY-LONG.
          05 C.
       01 PTA TYPEDEF USAGE POINTER TO TA.
       01 PTB TYPEDEF USAGE POINTER TO TB.
       01 PTC TYPEDEF USAGE POINTER TO TC.
       01 PA TYPE PTA.
       01 PB TYPE PTB.
       01 PC TYPE PTC.
       01 WA TYPE TA.
       01 WB TYPE TB.
       01 WC TYPE TC.
       PROCEDURE DIVISION.
           SET PA TO ADDRESS OF WA
           SET PB TO ADDRESS OF WB
           SET PC TO ADDRESS OF WC
           DISPLAY "OK"
           GOBACK.
END PROGRAM P3682N.
*>--- test
*> id: pb3224-set-function-address-external-first
*> rules: [SR-14.9.39.3-20]
*> portable: unverified
*>---
*> ISO §2023:14.9.39.3 SR20 over a receiving LIST (kb/Work PB3224). identifier-12 is written `{ identifier-12 } ...`
*> and the last sentence applies to EACH receiver:
*>   "The function-prototypes associated with identifier-12 and identifier-13 shall have the same signature."
*>   cite.py: OK  §2023:14.9.39.3 SR20  (Syntax rules)
*> FPE is restricted to EXTF, a function prototype definition this compilation group carries but implements nowhere
*> (§2023:12.3.8.4 GR11b), of NSDBL's signature, and is written FIRST; FPD is restricted to NSDBL (one USING formal).
*> (kb/Work PB2103: EXTF used to be a specifier with no information anywhere, which is REPO-1 now.) §2023:8.4.3.12.4 GR3 makes ADDRESS OF FUNCTION NSZERO a function-pointer restricted to NSZERO (none), whose
*> signature differs from NSDBL's. The same statement with FPD written first was always refused, so the verdict
*> must not depend on the order: COBOL1959 (prototype-pointer-signature).
IDENTIFICATION DIVISION.
FUNCTION-ID. EXTF IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
END FUNCTION EXTF.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSDBL.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
    COMPUTE L-RES = L-ARG * 2
    GOBACK.
END FUNCTION NSDBL.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSZERO.
DATA DIVISION.
LINKAGE SECTION.
01 L-RES PIC S9(9).
PROCEDURE DIVISION RETURNING L-RES.
    MOVE 0 TO L-RES
    GOBACK.
END FUNCTION NSZERO.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3224N4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NSDBL
    FUNCTION NSZERO
    FUNCTION EXTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FPD USAGE FUNCTION-POINTER TO NSDBL.
01 FPE USAGE FUNCTION-POINTER TO EXTF.
PROCEDURE DIVISION.
MAIN.
    SET FPE FPD TO ADDRESS OF FUNCTION NSZERO
    STOP RUN.
END PROGRAM PB3224N4.
*>--- test
*> id: pb3224_set_function_address_receiver_order
*> rules: [SR-14.9.39.3-20, GR-8.4.3.12.4-3]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
*> ISO §2023:14.9.39.3 SR20 over a receiving LIST - identifier-12 is written `{ identifier-12 } ...`, so the last
*> sentence applies to each receiver and WHERE one stands decides nothing:
*>   "The function-prototypes associated with identifier-12 and identifier-13 shall have the same signature."
*>   cite.py: OK  §2023:14.9.39.3 SR20  (Syntax rules)
*> GR3: "When function-prototype-name-1 is specified, the function-address-identifier has the characteristics
*>   of a function-pointer restricted to function-prototype-name-1."   cite.py: OK  §2023:8.4.3.12.4 GR3
*> FPE is restricted to EXTF, a function prototype definition this compilation group carries but implements nowhere
*> (§2023:12.3.8.4 GR11b), of the same signature as NSDBL, and FPD to NSDBL. The sender ADDRESS OF FUNCTION NSDBL is
*> restricted to NSDBL, so it meets SR20 for FPD and for FPE. The statement is accepted with FPE written first and
*> with FPD written first; the refusal twin is pb3224-set-function-address-external-first, which differs only in the
*> sender (NSZERO). (kb/Work PB2103: EXTF used to be a specifier with no information anywhere, whose signature the
*> compiler took as unknown; such a specifier is REPO-1 now, so the prototype states the signature.)
*> EXPECTED OUTPUT, derived line by line:
*>   FPE-SET FPD-SET   after `SET FPE FPD TO ADDRESS OF FUNCTION NSDBL` (§2023:14.9.39.4 GR14 stores the address in
*>                     each receiver) neither pointer is NULL.
*>   FPD-SET2 FPE-SET2 the same after the receivers are NULLed and written in the other order.
IDENTIFICATION DIVISION.
FUNCTION-ID. EXTF IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
END FUNCTION EXTF.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSDBL.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
    COMPUTE L-RES = L-ARG * 2
    GOBACK.
END FUNCTION NSDBL.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3224FM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NSDBL
    FUNCTION EXTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FPD USAGE FUNCTION-POINTER TO NSDBL.
01 FPE USAGE FUNCTION-POINTER TO EXTF.
PROCEDURE DIVISION.
MAIN.
    SET FPE FPD TO ADDRESS OF FUNCTION NSDBL
    IF FPE NOT = NULL DISPLAY "FPE-SET" END-IF
    IF FPD NOT = NULL DISPLAY "FPD-SET" END-IF
    SET FPE FPD TO NULL
    SET FPD FPE TO ADDRESS OF FUNCTION NSDBL
    IF FPD NOT = NULL DISPLAY "FPD-SET2" END-IF
    IF FPE NOT = NULL DISPLAY "FPE-SET2" END-IF
    STOP RUN.
END PROGRAM PB3224FM.
*>--- test
*> id: pb449-set-mixed-program-pointer-receivers
*> rules: [SR-14.9.39.3-21]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR21 - "Identifier-7 shall reference a data item of category program-pointer.
      *> Identifier-8 shall be of category program-pointer." Format 9's receiving brace is { identifier-7 } ...,
      *> so a program-pointer written among the receivers puts the statement under Format 9 and every OTHER
      *> receiver is in violation of the first sentence.
      *> ⛔ Both operands here are identifiers and both are numeric except PP1, so Format 9 matched syntactically
      *> and was the ONLY format whose receiving operand may be a program-pointer - yet SR21 was violated twice
      *> over and never asked, because the re-route sniffed only receivers[0] and the sender. The program
      *> compiled with zero diagnostics and aborted at run time with "arithmetic into a non-fixed-point target
      *> 'PP1'". kb/Work PB449; the data-pointer twin is pb449-set-mixed-pointer-receivers.
      *> Rejected from 2002: USAGE PROGRAM-POINTER and Format 9 are COBOL-2002 introductions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB449N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP1 USAGE PROGRAM-POINTER.
       01 WS-N PIC 9(4).
       01 WS-M PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N PP1 TO WS-M
           STOP RUN.
*>--- test
*> id: pb3224-set-program-address-unrestricted-first-identifier
*> rules: [SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 SR22 over a receiving LIST (kb/Work PB3224). identifier-7 is written `{ identifier-7 } ...`
      *> and the rule's condition is EACH receiver's own restriction:
      *>   "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address
      *>   NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22  (Syntax rules)
      *> RP is restricted to PB3224X (one USING formal); UPP is unrestricted and is written FIRST.
      *> The sender is identifier-1; only the program-prototype-name-1 arm is restricted (GR3), so an
      *> unrestricted sender is associated with no program-prototype and cannot have the same
      *> signature as RP's.
      *> Every other rule is met: both prototypes precede the program and are named in its REPOSITORY
      *> (§2023:8.4.3.13.3 SR3), RPT is a TYPEDEF (§2023:13.18.60.3 SR19). The same statement with RP written first was always
      *> refused, so the verdict must not depend on the order: COBOL1959 (prototype-pointer-signature) at
      *> every edition that has ADDRESS OF PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PB3224Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224X
           PROGRAM PB3224Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224X.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "PB3224Y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ADDRESS OF PROGRAM NM
           STOP RUN.
       END PROGRAM PB3224N3.
*>--- test
*> id: pb3224-set-program-address-unrestricted-first-literal
*> rules: [SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 SR22 over a receiving LIST (kb/Work PB3224). identifier-7 is written `{ identifier-7 } ...`
      *> and the rule's condition is EACH receiver's own restriction:
      *>   "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address
      *>   NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22  (Syntax rules)
      *> RP is restricted to PB3224X (one USING formal); UPP is unrestricted and is written FIRST.
      *> The sender is literal-1; only the program-prototype-name-1 arm is restricted (GR3), so an
      *> unrestricted sender is associated with no program-prototype and cannot have the same
      *> signature as RP's.
      *> Every other rule is met: both prototypes precede the program and are named in its REPOSITORY
      *> (§2023:8.4.3.13.3 SR3), RPT is a TYPEDEF (§2023:13.18.60.3 SR19). The same statement with RP written first was always
      *> refused, so the verdict must not depend on the order: COBOL1959 (prototype-pointer-signature) at
      *> every edition that has ADDRESS OF PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PB3224Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224X
           PROGRAM PB3224Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224X.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "PB3224Y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ADDRESS OF PROGRAM "PB3224Y"
           STOP RUN.
       END PROGRAM PB3224N2.
*>--- test
*> id: pb3224-set-program-address-unrestricted-first-prototype
*> rules: [SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 SR22 over a receiving LIST (kb/Work PB3224). identifier-7 is written `{ identifier-7 } ...`
      *> and the rule's condition is EACH receiver's own restriction:
      *>   "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address
      *>   NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22  (Syntax rules)
      *> RP is restricted to PB3224X (one USING formal); UPP is unrestricted and is written FIRST.
      *> The sender ADDRESS OF PROGRAM PB3224Y is restricted to PB3224Y (two USING formals, GR3), whose
      *> signature differs from RP's.
      *> Every other rule is met: both prototypes precede the program and are named in its REPOSITORY
      *> (§2023:8.4.3.13.3 SR3), RPT is a TYPEDEF (§2023:13.18.60.3 SR19). The same statement with RP written first was always
      *> refused, so the verdict must not depend on the order: COBOL1959 (prototype-pointer-signature) at
      *> every edition that has ADDRESS OF PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PB3224Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224X
           PROGRAM PB3224Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224X.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "PB3224Y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ADDRESS OF PROGRAM PB3224Y
           STOP RUN.
       END PROGRAM PB3224N1.
*>--- test
*> id: pb3224_set_program_address_receiver_order
*> rules: [SR-14.9.39.3-22, GR-8.4.3.13.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.39.3 SR22 over a receiving LIST - identifier-7 is written `{ identifier-7 } ...`, and the rule's
      *> condition is each receiver's own restriction, so WHERE a restricted receiver stands in the list decides
      *> nothing:
      *>   "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address
      *>   NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22  (Syntax rules)
      *> GR3: "When program-prototype-name-1 is specified, the program-address-identifier has the
      *>   characteristics of a program-pointer restricted to program-prototype-name-1."
      *>   cite.py: OK  §2023:8.4.3.13.4 GR3  (General rules)
      *> RP is restricted to PB3224A; UPP is an ordinary (unrestricted) program-pointer, which SR22 does not
      *> constrain. The sender ADDRESS OF PROGRAM PB3224A is restricted to the very prototype RP is restricted to,
      *> so SR22 is met for RP in either position, and GR3's address is stored in every receiver in the order
      *> written (§2023:14.9.39.4 GR16). The program is the accepted twin of the refusals
      *> pb3224-set-program-address-unrestricted-first-*, which differ only in the sender.
      *> EXPECTED OUTPUT, derived line by line:
      *>   UPP-SET   after `SET UPP RP TO ADDRESS OF PROGRAM PB3224A` UPP is no longer NULL.
      *>   RP-SET    ... and neither is RP.
      *>   PA OK     CALL through UPP activates the program GR2 identifies (PB3224D, externalized PB3224A).
      *>   PA OK     CALL through RP activates the same program.
      *>   UPP-SET2 / RP-SET2 / PA OK / PA OK   the same four lines after `SET RP UPP TO ...`, the receivers
      *>             in the other order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224A.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 X1 PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ADDRESS OF PROGRAM PB3224A
           IF UPP NOT = NULL DISPLAY "UPP-SET" END-IF
           IF RP NOT = NULL DISPLAY "RP-SET" END-IF
           CALL UPP USING X1
           CALL RP USING X1
           SET UPP RP TO NULL
           SET RP UPP TO ADDRESS OF PROGRAM PB3224A
           IF UPP NOT = NULL DISPLAY "UPP-SET2" END-IF
           IF RP NOT = NULL DISPLAY "RP-SET2" END-IF
           CALL UPP USING X1
           CALL RP USING X1
           STOP RUN.
       END PROGRAM PB3224M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224D AS "PB3224A".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       P-MAIN.
           DISPLAY "PA " L-X
           GOBACK.
       END PROGRAM PB3224D.
*>--- test
*> id: pointer_arith
*> rules: [SR-14.9.39.3-23, GR-14.9.39.4-20]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39 Format 10 (data-pointer-arithmetic) GR20: SET p UP|DOWN BY n increments/decrements the
      *> pointer's address by n BYTES. Here P is pointed at a 10-byte buffer; UP/DOWN BY moves it within the
      *> buffer, and a BASED 1-byte item rebased onto P reads the byte at the current address.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRARITH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF  PIC X(10) VALUE "ABCDEFGHIJ".
       01 P    USAGE POINTER.
       01 C    PIC X(1) BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF BUF.
           SET ADDRESS OF C TO P.
           DISPLAY "C0=" C.
           SET P UP BY 4.
           SET ADDRESS OF C TO P.
           DISPLAY "C4=" C.
           SET P DOWN BY 2.
           SET ADDRESS OF C TO P.
           DISPLAY "C2=" C.
           GOBACK.
END PROGRAM PTRARITH.
*>--- test
*> id: pb816-set-up-by-strong-restricted-pointer
*> rules: [SR-14.9.39.3-24]
*> portable: unverified
*>---
      *> kb/Work PB816. ISO 14.9.39.3 SR24 (Format 10): "Identifier-9 shall not be a data-pointer restricted to a type
      *> described with the STRONG phrase." P1 is restricted to REC-T, a STRONG TYPEDEF, so SET P1 UP BY and SET P1 DOWN BY
      *> are each refused COBOL0869 (the message names SR24); a list that includes it is refused once for it. P2 (an
      *> unrestricted pointer) and PW (restricted to the WEAK type REC-W) are legal receivers, and are the positive golden
      *> 2002/pb665_restricted_pointer_conforming. The record is addressed through the Format-7 sibling, which already
      *> screens the same restriction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB816N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 R-A PIC X(4).
       01 PTR-T IS TYPEDEF USAGE POINTER TO REC-T.
       01 REC-W IS TYPEDEF.
          05 W-A PIC X(4).
       01 PTR-W IS TYPEDEF USAGE POINTER TO REC-W.
       01 P1 TYPE PTR-T.
       01 PW TYPE PTR-W.
       01 HOLDER TYPE REC-T.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P1 TO ADDRESS OF HOLDER
           SET P1 UP BY 4
           SET P1 DOWN BY 2
           SET P2 P1 UP BY 1
           SET P2 UP BY 1
           SET PW UP BY 1
           STOP RUN.
*>--- test
*> id: pb64t1-set-locale-user-default-source
*> rules: [SR-14.9.39.3-25]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR25: "If USER-DEFAULT is specified as the first operand, identifier-10 or locale-name-1 shall be
      *> specified in the TO phrase" - the user default is set FROM a named or saved locale (14.9.39.4 GR22), never from
      *> SYSTEM-DEFAULT or from itself. COBOL1667 (kb/Work PB64 T1; DESIGN-locale-facility 7 rule d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR25.
       PROCEDURE DIVISION.
           SET LOCALE USER-DEFAULT TO SYSTEM-DEFAULT.
           STOP RUN.
