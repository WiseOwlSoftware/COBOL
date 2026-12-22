*>--- conformance-case
*> id: pb7702-address-of-restricted-pointer-to-null
*> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7702. SR19 of the SET statement (§2002:14.8.35.2, §2014:14.9.35.2, §2023:14.9.39.3): "If identifier-5 references a
      *> restricted data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer restricted
      *> to the same type. If data-name-1 is a strongly-typed group item or a restricted pointer, identifier-6 shall reference a
      *> data-pointer restricted to the type of data-name-1." The second sentence, of the receiver ADDRESS OF data-name-1, has no
      *> NULL, which is a data-pointer restricted to no type.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7702B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF.
          05 F PIC 9(4).
       01 TP TYPEDEF USAGE POINTER TO TS.
       01 V TYPE TP BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF V TO NULL
           STOP RUN.
