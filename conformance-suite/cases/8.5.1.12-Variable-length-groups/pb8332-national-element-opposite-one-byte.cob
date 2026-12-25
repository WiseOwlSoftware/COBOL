      *>--- conformance-case
      *> id: pb8332-national-element-opposite-one-byte
      *> rules: [GR-8.5.1.12.3-p2, GR-8.5.1.12.1-p4,
      *>    2014-GR-8.5.1.9.2-p2, 2014-GR-8.5.1.9-2]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The descriptions
      *>    of the tables and the MOVE are in the source text"}
      *> control: pb8332-national-element-opposite-one-byte-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> kb/Work PB8332: the lengths of table elements are compared in
      *> bytes.
      *>
      *> §2023:8.5.1.12.3 p2 (§2014:8.5.1.9.2): corresponding tables
      *> match "when the byte length of their elements is equal and
      *> their elements are compatible". Both tables start behind three
      *> characters, and their elements are groups of fixed length,
      *> which are always compatible (§2023:8.5.1.12.1 p4, §2014:8.5.1.9
      *> p4). NB is the number of bytes of a national character,
      *> which the compiler gives. K, 1 + 1 / NB with its fraction cut
      *> off (§2023:7.3.6.3 GR3), is 1 where a national character has
      *> more than one byte, and 2 where it has one. So an element of K
      *> alphanumeric characters never has the bytes of the national
      *> element, the tables do not match and the MOVE is not allowed
      *> (§2023:14.9.25.3 SR9, §2014:14.9.24.2 SR9). In the control the
      *> element has NB characters.
      *> Fails if the lengths are compared in characters: each element
      *> has one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NW PIC N.
       01 NB CONSTANT AS BYTE-LENGTH OF NW.
       01 K CONSTANT AS 1 + 1 / NB.
       01 V.
          05 VP PIC X(3).
          05 VT OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 6.
             10 VN PIC N USAGE NATIONAL.
       01 R.
          05 RP PIC X(3).
          05 RT OCCURS 3.
             10 RX PIC X(K).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE V TO R.
           STOP RUN.
