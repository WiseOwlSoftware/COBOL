*>--- conformance-case
*> id: set_address_of_a_based_restricted_pointer
*> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
*>    2002-SR-14.8.35.2-19]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.39.3 SR19 (§2014:14.9.35.2 SR19, §2002:14.8.35.2 SR19): "If
*> data-name-1 is a strongly-typed group item or a restricted pointer,
*> identifier-6 shall reference a data-pointer restricted to the type of
*> data-name-1."
*> B is a based item of the type PTRT, a pointer restricted to RECT. Q is
*> restricted to PTRT, the type of B, and takes the address of the restricted
*> pointer A, which has the characteristics of a pointer restricted to PTRT
*> (§2023:8.4.3.11.4 GR2). So B stands on A: A is seen to hold an address
*> through B, and the NULL stored in B is in A.
*> Fails if every sender is refused there, or if the sender is compared with
*> RECT, the type that B itself points to.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETBPTR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RECT TYPEDEF STRONG.
   05 F PIC 9(4).
01 PTRT TYPEDEF USAGE POINTER TO RECT.
01 PTRPT TYPEDEF USAGE POINTER TO PTRT.
01 X TYPE RECT.
01 A TYPE PTRT.
01 B TYPE PTRT BASED.
01 Q TYPE PTRPT.
PROCEDURE DIVISION.
MAIN-P.
    SET A TO ADDRESS OF X
    SET Q TO ADDRESS OF A
    SET ADDRESS OF B TO Q
    IF B = ADDRESS OF X DISPLAY "B IS A" ELSE DISPLAY "B IS NOT A" END-IF
    SET B TO NULL
    IF A = NULL DISPLAY "A IS NULL" ELSE DISPLAY "A IS NOT NULL" END-IF
    STOP RUN.
