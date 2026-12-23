      *>--- conformance-case
      *> id: g2-allocate-restricted-cd-record
      *> rules: [2002-SR-14.8.3.2-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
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
       01 W TYPE TPT BASED.
       01  F-E1 PIC ZZZ9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CP TYPE PTR-T.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V INITIALIZED RETURNING CP
           IF CP = NULL DISPLAY "CP NULL" ELSE DISPLAY "CP SET" END-IF
           SET ADDRESS OF W TO CP
           MOVE 7 TO F OF W
           MOVE F OF V TO F-E1
           DISPLAY "F=" F-E1
           STOP RUN.
