      *>--- conformance-case
      *> id: pb6317-receive-into-strong-group
      *> rules: [2002-SR-A.2.5.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6317 - §2002:A.2.5.2 SR2: "Identifier-1 shall
      *>   reference a data item of category alphanumeric." G1 is a
      *>   strongly-typed group item, whose class and category are its
      *>   type-name (§2002:8.5.2), so RECEIVE CI MESSAGE INTO G1 is
      *>   refused at COBOL-2002 (COBOL6171). The 85 text has no such
      *>   sentence and no TYPEDEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6317O1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 T1-A PIC X(5).
       01 G1 TYPE T1.
       COMMUNICATION SECTION.
       CD CI FOR INPUT STATUS KEY IS S1.
       PROCEDURE DIVISION.
       MAIN.
           RECEIVE CI MESSAGE INTO G1.
           STOP RUN.
