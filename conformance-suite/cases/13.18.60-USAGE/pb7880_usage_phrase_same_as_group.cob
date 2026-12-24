      *>--- conformance-case
      *> id: pb7880_usage_phrase_same_as_group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>     2002-SR-13.16.58.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> The phrase SIGNED or UNSIGNED is part of the clause. Each member
      *> here specifies its group's: SIGNED is the default of a clause that
      *> writes neither word (2023:5.2.6.3, the alternative of optional
      *> words alone), so A and B agree with G in either spelling. The
      *> values are the ends of each usage's range (2023:13.18.60.4 GR12):
      *> an UNSIGNED item holds 255 and 65535, a SIGNED one -127.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BINARY-CHAR.
           05  A USAGE BINARY-CHAR SIGNED.
       01  H USAGE BINARY-CHAR SIGNED.
           05  B USAGE BINARY-CHAR.
       01  K USAGE BINARY-SHORT UNSIGNED.
           05  K1.
               10  C USAGE BINARY-SHORT UNSIGNED.
               10  D.
       01  L USAGE IS BINARY-CHAR UNSIGNED.
           05  E USAGE IS BINARY-CHAR UNSIGNED.
       01  N-ED PIC -(6)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -127 TO A
           MOVE A TO N-ED
           DISPLAY N-ED
           MOVE -127 TO B
           MOVE B TO N-ED
           DISPLAY N-ED
           MOVE 65535 TO C D
           MOVE C TO N-ED
           DISPLAY N-ED
           MOVE D TO N-ED
           DISPLAY N-ED
           MOVE 255 TO E
           MOVE E TO N-ED
           DISPLAY N-ED
           STOP RUN.
