      *>--- conformance-case
      *> id: pb7897-status-for-a-renames-entry
      *> rules: [SR-13.18.62.3-4, 2002-SR-13.16.60.2-3,
      *>    2014-SR-13.18.62.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7897. A refusal: the data item that identifier-2
      *> references "shall be the operand of a VALIDATE statement" or
      *> be subordinate to one (§2023:13.18.62.3 SR4, §2014:13.18.62.2
      *> SR4, §2002:13.16.60.2 SR3).
      *> - R is no operand of a VALIDATE statement: "Identifier-1 shall
      *>  not reference a 66-level entry" (§2023:14.9.50.3 SR4,
      *>  §2014:14.9.46.2 SR4, §2002:14.8.46.2 SR4).
      *> - R is subordinate to no item: for an entry with the RENAMES
      *>  clause "there is no true concept of level" (§2023:8.5.1.3.2).
      *> Control: pb7897_status_for_the_renamed_items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7897A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
       66 R RENAMES A THRU B.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR R.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           DISPLAY "RAN"
           STOP RUN.
