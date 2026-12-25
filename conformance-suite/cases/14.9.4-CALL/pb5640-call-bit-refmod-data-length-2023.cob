      *>--- conformance-case
      *> id: pb5640-call-bit-refmod-data-length-2023
      *> rules: [SR-14.9.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 (kb/Work PB5640): an identifier-2 that is a
      *> bit data item passed by reference shall be described "such
      *> that it is aligned on a byte boundary and that subscripting
      *> and the leftmost position in a reference modification of
      *> identifier-2 consist of only fixed-point numeric literals or
      *> arithmetic expressions whose result is a positive integer". It
      *> says nothing of the length, so the data item L is allowed
      *> there (2002 and 2014 require a literal too:
      *> pb5640-call-bit-refmod-data-length). Fails if the rule of 2002
      *> and 2014 is applied, and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "PB5640T".
       01 L PIC 9(2) VALUE 8.
       01 B8 PIC 1(16) USAGE BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL PN USING BY REFERENCE B8 (1:L)
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM PB5640F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
       S-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PB5640T.
