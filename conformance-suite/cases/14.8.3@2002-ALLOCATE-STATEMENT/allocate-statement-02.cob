      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2alloc01_data_name_null_init
      *> rules: [2002-GR-14.8.3.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR9 - "If the INITIALIZED phrase is not
      *> specified and data-name-1 is specified, data items of class
      *> object or class pointer in the allocated storage are
      *> initialized to null". BR is a based strongly-typed record
      *> holding a data-pointer (BP), a program-pointer (BPP), an object
      *> reference (BO) and a table of data-pointers (BTP); none carries
      *> a VALUE. GR4b sets BR's address to the new storage, so each
      *> ALLOCATE BR without INITIALIZED must leave every one of them
      *> null. Derived lines:
      *>   1st ALLOCATE: BP NULL, BPP NULL, BO NULL, BTP NULL
      *>   SET BP and BTP(2) to ADDRESS OF W: BP SET, BTP SET (control)
      *>   2nd ALLOCATE: BP2 NULL, BTP2 NULL
      *> The content of BX (class alphanumeric) is undefined by the same
      *> rule and is never read.
      *> Fails if: any pointer or object reference in the new storage is
      *> not null (an uninitialized allocation, or a second ALLOCATE that
      *> hands back the first storage unreset: BP2 SET / BTP2 SET), or
      *> the SET control did not take effect (the second leg would then
      *> prove nothing).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALC01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W   PIC X(4) VALUE "ABCD".
       01 BRT TYPEDEF STRONG.
          05 BX  PIC X(4).
          05 BP  USAGE POINTER.
          05 BPP USAGE PROGRAM-POINTER.
          05 BO  USAGE OBJECT REFERENCE.
          05 BT  OCCURS 2.
             10 BTP USAGE POINTER.
       01 BR TYPE BRT BASED.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE BR
           IF BP = NULL DISPLAY "BP NULL" ELSE DISPLAY "BP SET" END-IF
           IF BPP = NULL DISPLAY "BPP NULL" ELSE DISPLAY "BPP SET"
           END-IF
           IF BO = NULL DISPLAY "BO NULL" ELSE DISPLAY "BO SET" END-IF
           IF BTP(2) = NULL DISPLAY "BTP NULL" ELSE DISPLAY "BTP SET"
           END-IF
           SET BP TO ADDRESS OF W
           SET BTP(2) TO ADDRESS OF W
           IF BP = NULL DISPLAY "BP NULL" ELSE DISPLAY "BP SET" END-IF
           IF BTP(2) = NULL DISPLAY "BTP NULL" ELSE DISPLAY "BTP SET"
           END-IF
           ALLOCATE BR
           IF BP = NULL DISPLAY "BP2 NULL" ELSE DISPLAY "BP2 SET" END-IF
           IF BTP(2) = NULL DISPLAY "BTP2 NULL" ELSE DISPLAY "BTP2 SET"
           END-IF
           GOBACK.
       END PROGRAM G2ALC01.
      *>--- test
      *> id: g2-allocate-restricted-cd-record
      *> rules: [2002-SR-14.8.3.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.3.2 SR4 - "If data-name-2 references a restricted
      *> data-pointer, data-name-1 shall be specified and shall
      *> reference a typed data item, and the data item referenced by
      *> data-name-2 shall be restricted to the type of data-name-1."
      *> CP is a data-pointer restricted to TPT through its TYPE
      *> clause (PTR-T), V is a based item of type TPT, so the
      *> ALLOCATE meets SR4. CP is a level-1 record under an output CD
      *> (§2002:A.1.2.2 SR9: "Record description entries subordinate
      *> to an output CD entry implicitly redefine the record area");
      *> PTR-T is not STRONG, so §2002:13.16.55.2 SR4 ("If type-name-1
      *> is described with the STRONG phrase, the subject of the entry
      *> shall not be implicitly or explicitly redefined") does not
      *> bar CP from that place.
      *> Expected: §2002:14.8.3.3 GR4a sets CP to the address of the
      *> storage ("CP SET"); GR7 initializes it as INITIALIZE V WITH
      *> FILLER ALL TO VALUE THEN TO DEFAULT, so the PIC 9(4) F is
      *> zero ("F=0000").
      *> Fails if the compiler refuses the TYPE-declared pointer
      *> record of the CD (kb/Work PB5761 refused it COBOL0899 while
      *> the USAGE POINTER spelling compiled), or if CP stays NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALC4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 V TYPE TPT BASED.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CP TYPE PTR-T.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V INITIALIZED RETURNING CP
           IF CP = NULL DISPLAY "CP NULL" ELSE DISPLAY "CP SET" END-IF
           DISPLAY "F=" F OF V
           GOBACK.
       END PROGRAM G2ALC4C.
      *>--- test
      *> id: g2-allocate-strong-group-cd-unrestricted
      *> rules: [2002-SR-14.8.3.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.3.2 SR5 - "If both data-name-1 and data-name-2 are
      *> specified and data-name-1 references a strongly-typed group
      *> item, the data item referenced by data-name-2 shall be
      *> restricted to the type of data-name-1."
      *> V is a based item of the strong type TPT; data-name-2 is CP,
      *> an UNRESTRICTED data-pointer that is a level-1 record under
      *> an output CD (§2002:A.1.2.2 SR9: "Record description entries
      *> subordinate to an output CD entry implicitly redefine the
      *> record area"), the 2002-only place data-name-2 can live.
      *> CP is not restricted to TPT, so the ALLOCATE (line 33) is
      *> nonconforming and shall be refused. The CP declaration itself
      *> is legal: a plain USAGE POINTER record under an output CD.
      *> Fails if the compiler accepts the ALLOCATE, or refuses the
      *> CD record instead of the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALC05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V RETURNING CP.
           STOP RUN.
