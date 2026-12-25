      *>--- conformance-case
      *> id: usage_restricted_pointer_in_typedef
      *> rules: [SR-13.18.60.3-18, 2014-SR-13.18.60.2-18,
      *>    2002-SR-13.16.58.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR18: "If type-name-1 is specified, the
      *> TYPEDEF clause shall be specified for the subject of the
      *> entry."
      *> The control of pb153-pointer-to-type-without-typedef: the same
      *> program with the violation removed (the entry specifies the
      *> TYPEDEF clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C023.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 P TYPEDEF USAGE POINTER TO TPT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
