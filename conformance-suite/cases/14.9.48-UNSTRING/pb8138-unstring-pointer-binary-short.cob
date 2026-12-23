      *>--- conformance-case
      *> id: pb8138-unstring-pointer-binary-short
      *> rules: [SR-14.9.48.3-6, 2014-SR-14.9.44.2-6,
      *>    2002-SR-14.8.44.2-6]
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8138 - the size of a STRING or UNSTRING pointer whose
      *> usage gives its range and which has no PICTURE.
      *> STRING, §2023:14.9.43.3 SR7 (§2002:14.8.39.2 SR6,
      *> §2014:14.9.39.2 SR7) and UNSTRING, §2023:14.9.48.3 SR6
      *> (§2002:14.8.44.2 SR6, §2014:14.9.44.2 SR6): the pointer is "of
      *> sufficient size to contain a value equal to 1 plus the size of
      *> the data item referenced".
      *> USAGE clause, §2023:13.18.60.4 GR12 (§2002:13.16.58.3 GR11,
      *> §2014:13.18.60.3 GR11): BINARY-CHAR is below 128, BINARY-CHAR
      *> UNSIGNED below 256, BINARY-SHORT below 32768.
      *> S is 32767 characters long: P would have to hold 32768.
      *> Refused.
      *> The control, one character shorter each, is
      *> pb8138_string_unstring_pointer_binary_fits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8138D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(32767) VALUE "AB,CD".
       01 R PIC X(4).
       01 P BINARY-SHORT VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING S DELIMITED BY "," INTO R WITH POINTER P.
           DISPLAY "RAN".
           STOP RUN.
